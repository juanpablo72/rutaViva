# 0001. Foundational technical decisions

- Status: Accepted
- Date: 2026-12-10

## Context

Ruta Viva is a portfolio trip-planning app, Android-first, built by a developer who is new to
Flutter and Firebase. It must work offline, run on Firebase's free **Spark** plan, and stay simple
enough to maintain alone while still showing professional engineering practices.

## Decisions

| Area | Decision | Why |
|---|---|---|
| Framework | Flutter stable, Dart 3, Material 3 | One codebase, iOS-ready, strong tooling. |
| Material library | `package:material_ui` instead of `package:flutter/material.dart` | Since Flutter 3.47 the SDK's Material library is deprecated in favor of the official `material_ui` package. `go_router` and `flutter_riverpod` already depend on it, and mixing both libraries yields two incompatible sets of types. |
| State | `flutter_riverpod`, no code generation | Testable, compile-safe dependency injection without `build_runner` complexity. |
| Navigation | `go_router` with an auth redirect | Declarative routes, deep-link ready, one place for the auth gate. |
| Models | Hand-written immutable classes | No `freezed`/`build_runner` in v1: fewer moving parts for a beginner. |
| Backend | Firebase Auth + Cloud Firestore with offline persistence | Free tier, built-in offline write queue and sync. |
| Not used | Firebase Storage, Cloud Functions | Both require the paid Blaze plan. Photos come from Wikimedia by URL; cascading deletes run client-side. |
| Map | `flutter_map` + OpenStreetMap data | No Google account or billing; provider can be swapped by config. |
| Search / POIs / photos | Photon, Overpass, Nominatim (reverse only), Wikimedia | Free and open data, used with a proper `User-Agent`, debounce, caching and rate limits. |
| Architecture | Feature-first, `presentation` → `domain` → `data` | Features stay isolated; external services sit behind domain interfaces. |
| Money | Integer minor units + ISO 4217 code | Avoids floating-point rounding errors (detailed in a later ADR). |
| Fonts | Plus Jakarta Sans bundled in `assets/fonts` (OFL) | Runtime font downloading breaks offline use. |
| Localization | `gen-l10n` with ARB files (`es`, `en`) | Official tooling; adding a language is one ARB file. |
| Package identity | Dart package `ruta_viva`; Android `applicationId` `com.jpmc.rutaviva` (unchanged) | The application id must match the Firebase app registration. |

## Consequences

- No server-side code: anything that would normally be a Cloud Function (cascading deletes,
  validation) is done on the client and enforced with Firestore security rules.
- Map tiles from `tile.openstreetmap.org` are for development only. A production tile provider
  must be chosen before release, and its terms decide whether offline region downloads are allowed
  (see a future ADR on offline strategy).
- Dependency versions are resolved by `flutter pub add` against the current Flutter stable SDK,
  never pinned from memory.
