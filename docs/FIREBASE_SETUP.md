# Firebase setup

One-time steps that need the project owner's Google account. Everything runs on the free **Spark**
plan. Replace `<project-id>` with your Firebase project id.

## 1. Enable the sign-in providers

1. Open the [Firebase console](https://console.firebase.google.com/) and choose the project.
2. Left menu → **Security** (or **Build**) → **Authentication** → **Get started** if it is shown.
3. **Sign-in method** tab → **Email/Password** → turn on the first switch only
   (leave "Email link" off) → **Save**.
4. **Add new provider** → **Google** → **Enable** → choose a support email → **Save**.

## 2. Register the debug SHA fingerprints

Google Sign-In only works for apps signed with a registered key. Each computer has its own debug key.

Windows (PowerShell):

```powershell
keytool -list -v -alias androiddebugkey -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android
```

macOS / Linux:

```bash
keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android
```

1. Copy the values after `SHA1:` and `SHA256:`.
2. Firebase console → gear icon → **Project settings** → **General** → **Your apps** → Android app.
3. **Add fingerprint** → paste the SHA-1 → **Save**. Repeat with the SHA-256.

## 3. Download the configuration again

Do this **after** steps 1 and 2: the file must include the web OAuth client that they create.

```bash
flutterfire configure --project=<project-id> --platforms=android
```

Check that `android/app/google-services.json` contains an `oauth_client` entry with
`"client_type": 3`. Then stop the app and run `flutter run` again (hot reload is not enough).

## 4. Deploy the Firestore rules

The database must exist (**Firestore Database** → **Create database** → production mode).
Deploying replaces the rules that are currently live.

```bash
firebase deploy --only firestore:rules --project <project-id>
```

Add `--dry-run` to only check that they compile. The live rules are shown in
**Firestore Database** → **Rules**.

## Before publishing

Google Sign-In fails in release builds until these fingerprints are registered as in step 2:

- [ ] SHA-1 and SHA-256 of the **upload (release) keystore**.
- [ ] SHA-1 and SHA-256 of the **Play App Signing** key (Play Console → the app →
      **App integrity** → **App signing**). Google re-signs the app with it, so the version
      installed from the store uses this key and not yours.

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| "This sign-in method is not available right now" | Provider not enabled (step 1) |
| "Google sign-in is not available right now" | `google-services.json` has no web client: repeat step 3 |
| The Google dialog closes and nothing happens | Usually a missing SHA fingerprint: Android reports it as "canceled". The debug console shows the original error |
| Sign-in works but `users/{uid}` is not created | Rules not deployed (step 4). It is retried on the next app start |
