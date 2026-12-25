# Data model

Cloud Firestore. Every document lives under its owner's `users/{uid}`, which is what the
[security rules](../firestore.rules) enforce; everything else is denied. The target model for v1 is
in [`CLAUDE.md`](../CLAUDE.md) §4; this document covers what is implemented.

## `users/{uid}`

| Field | Type | Notes |
|---|---|---|
| `displayName` | string, up to 100 | May be empty |
| `email` | string, up to 320 | |
| `createdAt` | timestamp | Server time on creation, immutable |
| `preferredLocale` | string, up to 10, optional | Not written yet |

Created on the first sign-in if missing, and never overwritten. If that write fails, signing in
still succeeds and the write is retried on the next sign-in or app start.

## Account deletion

Without Cloud Functions the app deletes everything itself, in this order:

1. Re-authenticate (password or Google).
2. Delete the subcollections of each trip, then the trips, then `users/{uid}`, in batches of 400.
3. Delete the Firebase Auth account.

Firestore does not delete subcollections with their parent. **A new collection must be added to
`FirestoreUserDataSource`** or its data will outlive the account. Reasons for the order are in
[ADR 0002](adr/0002-authentication.md).
