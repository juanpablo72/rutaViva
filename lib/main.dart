import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/data/firestore_user_data_source.dart';
import 'features/auth/data/google_identity_client.dart';
import 'features/auth/presentation/auth_providers.dart';
import 'features/settings/data/shared_prefs_settings_repository.dart';
import 'features/settings/presentation/settings_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Offline-first: reads come from the local cache when there is no
  // connection, and writes are queued and synced later.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: 100 * 1024 * 1024,
  );

  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: SharedPrefsSettingsRepository.keys,
    ),
  );

  final authRepository = FirebaseAuthRepository(
    auth: FirebaseAuth.instance,
    google: PluginGoogleIdentityClient(GoogleSignIn.instance),
    userData: FirestoreUserDataSource(FirebaseFirestore.instance),
  );
  // Retries the profile of a restored session in case its first write failed.
  unawaited(authRepository.ensureProfile());

  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        settingsRepositoryProvider.overrideWithValue(
          SharedPrefsSettingsRepository(prefs),
        ),
      ],
      child: const RutaVivaApp(),
    ),
  );
}
