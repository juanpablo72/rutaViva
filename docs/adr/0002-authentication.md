# 0002. Authentication and account deletion

- Status: Accepted
- Date: 2026-12-24

## Context

Users sign in with email or Google, must stay signed in offline, and must be able to delete their
account inside the app (a Google Play requirement). There is no server code (Spark plan).

## Decisions

| Topic | Decision | Why |
|---|---|---|
| Session gate | One `go_router` redirect driven by `userChanges()` | Firebase stores the session on the device and emits it immediately, so it works offline. Screens never navigate by hand after signing in or out. |
| Google | `google_sign_in` 7: `initialize()` once, `authenticate()`, ID token to Firebase | Version 7 replaced `signIn()` and separated authentication from authorization. The app needs no Google scopes, so it never requests an access token. |
| Deleting an account | Always re-authenticate first, then delete data, then the account | Firebase rejects deletion without a recent sign-in. Finding that out after erasing the data would leave an empty account, and deleting the account first would lose the permission to erase the data. |
| Profile document | Best effort, retried on app start | A Firestore problem must not block signing in. |
| Password reset | Same confirmation whether or not the account exists | Avoids revealing who is registered. |
| Tests | Hand-written fakes plus `fake_cloud_firestore` | No extra mocking dependency. |

## Consequences

- Deletion needs a connection. If it is interrupted, the account still exists and the user can retry.
- On Android some Google configuration errors are reported as "canceled", which the UI ignores.
  Debug builds log the original error.
- Email addresses are not verified in v1.
