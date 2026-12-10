# CLAUDE.md — Ruta Viva

This file is the source of truth for how this project is built. Read it fully before doing anything, and re-read the relevant section before each phase. The phase-by-phase tasks live in `docs/PROMPTS.md`.

## 1. Project

**Ruta Viva** is a trip-planning app for travelers. A user plans a trip (for example, a first visit to Bogotá), saves places from a map, organizes them in a day-by-day itinerary, tracks visited vs. pending places like a to-do list, and controls the trip budget in multiple currencies. It works offline as well as online.

- Primary target: **Android** (Google Play). Keep the code iOS-ready (no Android-only APIs outside platform folders), but iOS is not built or published in v1.
- This is a **portfolio project**: code quality, documentation, Git hygiene and UI/UX polish matter as much as features.
- The owner is a **beginner in Flutter and Firebase**. Work like a senior mobile engineer: explain decisions briefly in PR descriptions and ADRs, and list every manual step the owner must do (Firebase console, keystores, Play Console) explicitly. Never assume they did something silently.

### Identity

- App name: **Ruta Viva** (display name, in all languages).
- Dart package name: `ruta_viva`.
- Android `applicationId` / iOS bundle id: whatever the project was created with (read `android/app/build.gradle*`). **Never change it.** It must match the Firebase app registration.

### Language rules

- Code, comments, identifiers, commit messages, branch names, PRs and developer docs: **English**.
- User-facing text: **only through ARB localization files** (`es` and `en` in v1). Zero hardcoded UI strings.
- `README.md` in English plus `README.es.md` in Spanish.

## 2. Stack and decisions

Do not hardcode versions from memory. Use `flutter pub add <pkg>` so pub.dev resolves the latest compatible version, and read each package's current docs, because several of these packages changed their APIs recently (notably `google_sign_in`, `flutter_riverpod`, `go_router` and `flutter_map`).

| Concern | Decision |
|---|---|
| Framework | Flutter stable, Dart 3, null safety, Material 3 |
| State management | `flutter_riverpod` (no code generation in v1) |
| Navigation | `go_router` with an auth redirect |
| Models | Immutable hand-written Dart classes with `fromFirestore` / `toFirestore`. No freezed or build_runner in v1, to keep the project simple |
| Auth | Firebase Auth: email + password (with password reset) and Google Sign-In |
| Database | Cloud Firestore with offline persistence enabled |
| Not used | **Firebase Storage and Cloud Functions** (they require the paid plan). The project must run on the free Spark plan |
| Map | `flutter_map` + `latlong2`. Free, no Google account needed |
| Offline map | `flutter_map_tile_caching` |
| Place search | Photon geocoder (OpenStreetMap data, supports autocomplete). Nominatim only for reverse geocoding |
| Nearby categories | Overpass API (cafes, restaurants, pharmacies, ATMs, hospitals, etc.) |
| Place photos | Wikipedia / Wikimedia Commons through the OSM `wikidata`, `wikipedia` or `wikimedia_commons` tags. Store attribution and license for every photo |
| Images cache | `cached_network_image` with a custom `CacheManager` (long stale period, large object limit) so photos survive offline for the whole trip |
| Connectivity | `connectivity_plus` |
| Preferences | `shared_preferences` (theme, locale) |
| Localization | Flutter `gen-l10n`, `lib/l10n/app_en.arb` and `app_es.arb`. Adding a language means adding one ARB file and one supported-locale entry |
| Currency | `intl` for formatting. Exchange rates from a free keyless API such as `open.er-api.com` (verify coverage of VES and COP and the terms of use), cached locally, always overridable by hand |
| Charts | `fl_chart` or a custom painter |
| Fonts | Bundle the font files in `assets/fonts/` (do **not** use runtime `google_fonts`, which breaks offline). Suggested: Plus Jakarta Sans (OFL license) |
| Lints | `flutter_lints`, treat warnings as errors in CI |
| Tests | Unit tests for domain logic, widget tests for key screens, `fake_cloud_firestore` for repositories |

Ask the owner before adding any dependency that is not in this table, and justify it in the PR.

### External services etiquette (important)

- Send a descriptive `User-Agent` (`RutaViva/<version> (<contact or repo URL>)`) on every request to OSM, Photon, Overpass, Nominatim and Wikimedia.
- Debounce search input (at least 400 ms), cancel stale requests, cache results, and never fire requests on every keystroke.
- Nominatim: max 1 request per second.
- Overpass: bounded queries (`around:` radius or bbox), explicit `[timeout:]`, limited result counts, and a fallback mirror.
- Map tiles: the public `tile.openstreetmap.org` server may be used for **development only** and forbids bulk or offline downloading. The tile URL template, provider name and API key must live in one config file, read from `--dart-define` values. Before implementing offline region downloads, verify that the chosen production tile provider (a free tier such as MapTiler or Stadia) allows it. If none does, restrict offline support to passive caching of tiles the user has already viewed, and document that limitation honestly in the README.
- Always show attribution on the map: "© OpenStreetMap contributors" plus the tile provider, and credit Wikimedia authors/licenses wherever a photo is displayed.
- All external services sit behind repository interfaces in the domain layer, so a provider can be swapped without touching UI.

## 3. Architecture

Feature-first, three layers per feature (`presentation` → `domain` → `data`). Repository interfaces live in `domain`; implementations in `data`. Providers wire them.

```
lib/
  main.dart
  app.dart
  l10n/                      # ARB files
  core/
    config/                  # tile provider, endpoints, feature flags
    theme/                   # app_colors.dart, app_theme.dart, typography, gradients
    routing/                 # go_router setup, route names
    network/                 # http client, user-agent, retry, cache helpers
    errors/                  # Failure types, localized error mapping
    utils/                   # money, dates, haversine, debouncer
    widgets/                 # shared UI: gradient header, skeletons, empty states, stamp
  features/
    auth/          { data, domain, presentation }
    trips/         { data, domain, presentation }
    places/        { data, domain, presentation }
    map/           { data, domain, presentation }
    itinerary/     { data, domain, presentation }
    budget/        { data, domain, presentation }
    passport/      { data, domain, presentation }
    settings/      { data, domain, presentation }
test/                        # mirrors lib/
docs/
```

Navigation model: Auth gate → **Home** (list of trips, passport entry, settings) → **Trip** screen with bottom navigation: **Plan** (itinerary), **Places** (to-do list), **Map**, **Budget**.

Rules:
- No Firebase, HTTP or platform calls inside widgets. Widgets talk to providers; providers talk to repositories.
- Every async operation has loading, empty, error and offline states designed, not defaulted.
- Errors are mapped to typed `Failure`s and shown with localized messages. Never show raw exceptions.
- Prefer small widgets and `const` constructors. Files under about 300 lines.

## 4. Data model (Firestore)

Money is always stored as **integer minor units + ISO 4217 currency code**, never as floating point.

```
users/{uid}
  displayName, email, createdAt, preferredLocale?

users/{uid}/trips/{tripId}
  name, destinationName, destinationLat, destinationLng,
  startDate, endDate, baseCurrency, budgetTotalMinor,
  coverImageUrl?, coverAttribution?, createdAt, updatedAt

users/{uid}/trips/{tripId}/places/{placeId}
  osmType, osmId, name, category, lat, lng, address?,
  status: "planned" | "visited", visitedAt?, notes?,
  photoUrl?, photoAttribution?, wikidataId?, createdAt

users/{uid}/trips/{tripId}/activities/{activityId}
  title, date, startMinutes?, durationMinutes?, placeId?, notes?,
  sortOrder, done

users/{uid}/trips/{tripId}/expenses/{expenseId}
  amountMinor, currency, rateToBase, rateSource: "auto" | "manual",
  rateDate, baseAmountMinor, category, date, note?, placeId?
```

- Do **not** store device-local file paths in Firestore. Photos are cached on disk by URL.
- Deleting a trip deletes its subcollections (client-side batched deletion, since Cloud Functions are not available).
- Security rules (`firestore.rules`, versioned in the repo): a signed-in user can read and write only documents under `users/{their uid}/**`. Everything else is denied. Validate basic field types and sizes. Add rule tests if feasible.

## 5. Design system: "Aurora"

Goal: a standout, modern, polished UI. Not a default Material look. References the owner likes: soft indigo-to-magenta gradients, very rounded cards, bottom sheets over a map, a financial-style analytics ring, glassy elevated cards.

### Colors (`core/theme/app_colors.dart`)

| Token | Hex | Use |
|---|---|---|
| primary | `#5B4BFF` | Main actions, "planned" pins, selected states |
| primaryDark | `#3A2FC4` | Pressed states, dark header |
| secondary | `#FF5FA2` | Gradient end, highlights, favorites |
| accent | `#FFB547` | Budget highlights, warnings, food category |
| visited | `#12B886` | "Visited" decorative use (tints, rings) |
| visitedStrong | `#0E9F6E` | "Visited" pin fill and any fill that carries a white icon |
| bgLight | `#F6F5FF` | Light background |
| surfaceLight | `#FFFFFF` | Cards |
| textLight | `#1B1B3A` | Text on light |
| textMutedLight | `#6B6B8D` | Secondary text on light |
| bgDark | `#0F0E1F` | Dark background |
| surfaceDark | `#1A1833` | Dark cards |
| hero gradient | `#5B4BFF → #B05CFF → #FF5FA2` | Headers, hero cards, login |

Accessibility is non-negotiable: text must be at least 4.5:1 and icons or graphics at least 3:1. White on primary passes. **White small text on secondary, accent and `#12B886` fails**, so use dark text (`textLight`) or tinted backgrounds there. Verify every pairing with a contrast check and record the results in `docs/DESIGN_SYSTEM.md`. Support light and dark themes, following the system by default.

### Map pins

- Planned: primary fill, bookmark icon.
- Visited: `visitedStrong` fill, check icon.
- Both: 2.5 px white border, so they separate from park-green and water-blue in the map tiles. Never rely on color alone, because the icon differs too (color-blind friendly).
- Category colors are used only in chips and list icons, not on pins.

### Look and feel

- Rounded geometry (cards 20–28 px radius), generous spacing, soft layered elevation, gradient hero headers, subtle glass effects used sparingly.
- Draggable bottom sheet over the map with a place card (photo, name, category, distance, status chip, save/visit actions).
- Trip home shows a hero card with the destination, a countdown ("12 days to go") and trip progress.
- Budget screen: donut ring (spent vs. remaining), category breakdown, daily-budget suggestion.
- **Passport**: when a place is marked visited, a stamp animates onto the passport with haptic feedback. This is the signature feature of the app.
- Motion: 200–350 ms, `easeOutCubic`, shared-element (Hero) transitions between list and detail, skeleton loaders, illustrated empty states. Respect the system "reduce motion" setting.
- Offline: a subtle persistent indicator when there is no connection. Features that need the network explain why, and everything stored is still usable.

## 6. Git workflow

Git Flow, simplified. The remote repository already exists.

- `main`: always releasable, protected, tagged `vX.Y.Z` (semantic versioning). Only receives merges from `release/*` and `hotfix/*`.
- `develop`: integration branch. Default working base.
- Short-lived branches from `develop`, named `<type>/<scope>-<short-description>` in kebab-case:
  `feature/auth-firebase`, `feature/trips-crud`, `feature/places-map`, `fix/budget-rounding`, `chore/ci-pipeline`, `docs/architecture`, `refactor/network-client`.
- `release/1.0.0` from `develop` for release prep. `hotfix/1.0.1-<description>` from `main`.
- **Conventional Commits**: `feat(auth): add Google Sign-In`, `fix(budget): round minor units correctly`, `docs: add data model`, `chore(ci): run tests on PRs`, `test(trips): cover date validation`. Imperative mood, subject under 72 characters, body explains the why when non-obvious.
- Pull requests into `develop` with squash merge, using `.github/pull_request_template.md` (summary, screenshots, test steps, checklist). Do not push directly to `develop` or `main`, except the initial bootstrap commit.
- Never commit secrets: keystores (`*.jks`, `key.properties`), `.env`, tile-provider API keys, service account files. Keep them in `.gitignore`.
- Firebase client config: `lib/firebase_options.dart` is committed (it is public by design, and protected by Firestore rules and key restrictions). `android/app/google-services.json` is git-ignored, and `google-services.json.example` documents it.

### CI (`.github/workflows/ci.yml`)

On pull requests and pushes to `develop` and `main`: setup Flutter, `flutter pub get`, `flutter gen-l10n`, `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test --coverage`. CI must not require secrets.

## 7. Documentation deliverables

Maintain these as the project grows. A feature is not done until its docs are updated.

- `README.md` (EN) and `README.es.md`: badges, what/why, feature list, screenshots or GIFs, tech stack, architecture diagram (Mermaid), setup (Flutter, Firebase via `flutterfire configure`, SHA keys, tile provider key via `--dart-define`), run, test, build, roadmap, license, and data-source attribution (OpenStreetMap, Photon, Overpass, Wikimedia).
- `docs/ARCHITECTURE.md`, `docs/DATA_MODEL.md`, `docs/DESIGN_SYSTEM.md`, `docs/RELEASE.md` (Play Store checklist), `docs/PRIVACY_POLICY.md` (ready for GitHub Pages), `docs/adr/NNNN-title.md` (short Architecture Decision Records: map provider, offline strategy, money as minor units, no Firebase Storage, etc.).
- `CONTRIBUTING.md`, `CHANGELOG.md` (Keep a Changelog format), `LICENSE` (MIT), issue and PR templates.

## 8. Working agreements

1. Work **one phase at a time**, on its own branch, using `docs/PROMPTS.md`. Do not start the next phase until the owner approves.
2. Before every commit: `dart format .`, `flutter analyze`, `flutter test` all clean.
3. Small, focused commits. Update docs and the CHANGELOG in the same PR as the feature.
4. When something needs the owner (Firebase console toggles, SHA fingerprints, keystore, Play Console), do not guess or fake it. Add it to a **"Manual steps for the owner"** list with exact click-by-click instructions, and stop at that point if it blocks verification.
5. If a requirement conflicts with reality (a service's terms forbid something, a package changed its API), say so, propose the best alternative, and record it in an ADR.
6. At the end of each phase, report: what was done, how to run and test it manually (step list), what is pending, and any risks.
7. Do not add features outside the current phase. Ideas go to the roadmap in the README.

## 9. Definition of done (per feature)

- Works online and offline, with loading, empty, error and offline states.
- Localized in `es` and `en`, with no hardcoded strings.
- Works in light and dark themes, at 200% text scale, and passes the contrast rules.
- Unit and widget tests for the logic and key screens; analyzer and formatter clean; CI green.
- Docs and CHANGELOG updated; PR description written with test steps.

## 10. Out of scope for v1

Social features and sharing trips with other users, turn-by-turn navigation, Google Maps SDK, push notifications, iOS release, monetization.
