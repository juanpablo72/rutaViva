import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruta_viva/core/errors/failure.dart';
import 'package:ruta_viva/features/auth/domain/app_user.dart';
import 'package:ruta_viva/features/settings/domain/app_settings.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_settings_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;
  setUp(() => auth = FakeAuthRepository());

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
  }

  testWidgets('signs in and the gate opens home', (tester) async {
    await pumpApp(tester, auth: auth);
    await tester.enterText(field('Email'), 'ana@example.com');
    await tester.enterText(field('Password'), 'secret');
    await tapText(tester, 'Sign in');

    expect(auth.calls, ['signIn ana@example.com secret']);
    expect(find.text('My trips'), findsOneWidget);
  });

  testWidgets('invalid input is explained and never sent', (tester) async {
    await pumpApp(tester, auth: auth);
    await tapText(tester, 'Sign in');
    expect(find.text('This field is required'), findsNWidgets(2));

    // Once shown, errors update while typing.
    await tester.enterText(field('Email'), 'ana');
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    await tester.enterText(field('Email'), 'ana@example.com');
    await tester.pump();
    expect(find.text('Enter a valid email'), findsNothing);
    expect(auth.calls, isEmpty);
  });

  testWidgets('registers with a strong password', (tester) async {
    await pumpApp(tester, auth: auth);
    await tapText(tester, 'New here? Create an account');
    await tester.enterText(field('Name'), 'Ana');
    await tester.enterText(field('Email'), 'ana@example.com');
    await tester.enterText(field('Password'), 'short');
    await tapText(tester, 'Create account');
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    expect(auth.calls, isEmpty);

    await tester.enterText(field('Password'), 'secret123');
    await tapText(tester, 'Create account');
    expect(auth.calls, ['register Ana ana@example.com secret123']);
    expect(find.text('My trips'), findsOneWidget);
  });

  testWidgets('failures are shown and cancelling Google is silent', (
    tester,
  ) async {
    await pumpApp(tester, auth: auth);
    auth.failure = const NetworkFailure();
    await tapText(tester, 'Continue with Google');
    expect(find.textContaining('No connection'), findsOneWidget);

    auth.failure = const AuthFailure(AuthFailureReason.cancelled);
    await tapText(tester, 'Continue with Google');
    expect(find.textContaining('No connection'), findsNothing);
    expect(find.text('Sign-in was cancelled.'), findsNothing);
  });

  testWidgets('shows progress and ignores taps while busy', (tester) async {
    await pumpApp(tester, auth: auth);
    auth.gate = Completer<void>();
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    expect(auth.calls, ['google']);

    auth.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('My trips'), findsOneWidget);
  });

  testWidgets('the password can be revealed', (tester) async {
    await pumpApp(tester, auth: auth);
    bool obscured() => tester
        .widget<EditableText>(
          find.descendant(
            of: field('Password'),
            matching: find.byType(EditableText),
          ),
        )
        .obscureText;
    expect(obscured(), isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(obscured(), isFalse);
  });

  testWidgets('password reset keeps the email and confirms neutrally', (
    tester,
  ) async {
    await pumpApp(tester, auth: auth);
    await tester.enterText(field('Email'), 'ana@example.com');
    await tapText(tester, 'Forgot your password?');
    await tapText(tester, 'Send link');

    expect(auth.calls, ['reset ana@example.com en']);
    expect(find.text('Check your inbox'), findsOneWidget);
    await tapText(tester, 'Back to sign in');
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('signing out asks first and returns to login', (tester) async {
    auth.user = testUser;
    await pumpApp(tester, auth: auth);
    await openSettings(tester);
    await tapText(tester, 'Sign out');
    expect(auth.calls, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(auth.calls, ['signOut']);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('deleting the account requires the right password', (
    tester,
  ) async {
    auth.user = testUser;
    await pumpApp(tester, auth: auth);
    await openSettings(tester);
    await tapText(tester, 'Delete account');
    final confirm = find.widgetWithText(FilledButton, 'Delete account');

    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsOneWidget);
    expect(auth.calls, isEmpty);

    auth.failure = const AuthFailure(AuthFailureReason.invalidCredentials);
    await tester.enterText(field('Password'), 'bad');
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Incorrect email or password.'),
      ),
      findsOneWidget,
    );

    auth.failure = null;
    await tester.enterText(field('Password'), 'secret123');
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(auth.calls, ['delete bad', 'delete secret123']);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Google accounts are not asked for a password', (tester) async {
    auth.user = const AppUser(
      uid: 'u1',
      email: 'ana@example.com',
      methods: {SignInMethod.google},
    );
    await pumpApp(tester, auth: auth);
    await openSettings(tester);
    await tapText(tester, 'Delete account');
    expect(field('Password'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
    await tester.pumpAndSettle();
    expect(auth.calls, ['delete null']);
  });

  for (final theme in [ThemePreference.light, ThemePreference.dark]) {
    for (final language in ['es', 'en']) {
      testWidgets(
        'no overflow at 200% text on a small phone (${theme.name}, $language)',
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 640)
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          final settings = FakeSettingsRepository(
            AppSettings(themePreference: theme, languageCode: language),
          );

          await pumpApp(tester, auth: auth, settings: settings);
          final toggle = find.byType(TextButton).last;
          await tester.ensureVisible(toggle);
          await tester.pumpAndSettle();
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          expect(find.byType(TextFormField), findsNWidgets(3));

          await tester.ensureVisible(find.byType(FilledButton));
          await tester.pumpAndSettle();
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
