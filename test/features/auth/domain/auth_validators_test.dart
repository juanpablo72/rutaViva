import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_viva/features/auth/domain/auth_validators.dart';

void main() {
  test('name must not be blank', () {
    expect(AuthValidators.name('   '), FieldIssue.empty);
    expect(AuthValidators.name('Ana'), isNull);
  });

  group('email', () {
    test('empty', () => expect(AuthValidators.email(' '), FieldIssue.empty));

    for (final value in [
      'a@b.co',
      'ana.maria+viajes@mail.example.com',
      'ANA@Example.COM',
      ' ana@example.com ',
    ]) {
      test('accepts "$value"', () {
        expect(AuthValidators.email(value), isNull);
      });
    }

    for (final value in [
      'ana',
      'ana@',
      '@example.com',
      'ana@example',
      'ana@example..com',
      'ana maria@example.com',
    ]) {
      test('rejects "$value"', () {
        expect(AuthValidators.email(value), FieldIssue.invalidEmail);
      });
    }
  });

  test('new password needs length, a letter and a number', () {
    expect(AuthValidators.newPassword(''), FieldIssue.empty);
    expect(AuthValidators.newPassword('abc1234'), FieldIssue.passwordTooShort);
    expect(
      AuthValidators.newPassword('abcdefgh'),
      FieldIssue.passwordTooSimple,
    );
    expect(
      AuthValidators.newPassword('12345678'),
      FieldIssue.passwordTooSimple,
    );
    expect(AuthValidators.newPassword('ñandú123'), isNull);
  });

  test('existing password only has to be present', () {
    expect(AuthValidators.existingPassword(''), FieldIssue.empty);
    expect(AuthValidators.existingPassword('abc'), isNull);
  });
}
