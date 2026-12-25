# Ruta Viva

[![CI](https://github.com/juanpablo72/rutaViva/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/juanpablo72/rutaViva/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

*Leer en español: [README.es.md](README.es.md)*

**Ruta Viva** is a trip-planning app for travelers. Plan a trip, save places from a map, organize
them in a day-by-day itinerary, check off visited places like a to-do list and keep the budget under
control in any currency — online or offline.

> 🚧 **Status:** Phase 1 (authentication). Features below are the v1 plan; see the [roadmap](#roadmap).

## Features

- 🔐 Email and Google sign-in, with in-app account deletion
- 🧳 Trips with destination search, dates, base currency and budget
- 🗺️ Map with place search, nearby essentials (cafés, ATMs, pharmacies…) and photos from Wikimedia
- ✅ Places as a to-do list: planned vs. visited, synced with the map
- 📅 Day-by-day itinerary with drag-to-reorder and a "route of the day"
- 💸 Multi-currency budget with automatic or manual exchange rates
- 🛂 Passport: a stamp for every place you visit
- 📴 Offline-first: everything you saved works without a connection
- 🌗 Light and dark themes · 🇪🇸 Spanish and 🇬🇧 English

## Screenshots

_Coming in Phase 7._

## Tech stack

| Concern | Choice |
|---|---|
| Framework | Flutter (Material 3 via `material_ui`) |
| State | Riverpod |
| Navigation | go_router |
| Backend | Firebase Auth, Cloud Firestore (offline persistence) — free Spark plan |
| Map and places | flutter_map, OpenStreetMap, Photon, Overpass, Wikimedia |
| Localization | gen-l10n (ARB) |

Architecture decisions are recorded in [`docs/adr`](docs/adr).

## Architecture

```mermaid
flowchart LR
  subgraph Feature["Each feature (auth, trips, places, map, …)"]
    P[presentation<br/>widgets + Riverpod providers] --> D[domain<br/>models + repository interfaces]
    DA[data<br/>repository implementations] --> D
  end
  DA --> FS[(Cloud Firestore<br/>offline cache)]
  DA --> FA[Firebase Auth]
  DA --> OSM[OSM services<br/>Photon · Overpass · Wikimedia]
```

Widgets never call Firebase or HTTP directly: they talk to providers, which talk to repositories.
Details in `docs/ARCHITECTURE.md` _(coming soon)_, [`docs/DATA_MODEL.md`](docs/DATA_MODEL.md)
and [`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md).

## Getting started

### Prerequisites

- Flutter stable (`flutter --version`) and Android Studio with an emulator
- Node.js (for the Firebase CLI)
- A Firebase project on the free Spark plan

### Setup

```bash
git clone https://github.com/juanpablo72/rutaViva.git
cd rutaViva
flutter pub get

# Firebase (once per machine)
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-firebase-project-id> --platforms=android
```

`flutterfire configure` creates `lib/firebase_options.dart` (committed) and
`android/app/google-services.json` (git-ignored, see `android/app/google-services.json.example`).

Then enable the sign-in providers, register your SHA fingerprints and deploy the Firestore rules:
see [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md).

_The map tile provider key (`--dart-define`) is documented in a later phase._

### Run

```bash
flutter run
```

### Test

```bash
dart format .
flutter analyze
flutter test
```

### Build

_Release build instructions arrive in Phase 8 (`docs/RELEASE.md`)._

## Roadmap

- [x] Phase 0 — Foundations: theme, localization, routing, CI
- [x] Phase 1 — Authentication (email and Google)
- [ ] Phase 2 — Trips
- [ ] Phase 3 — Map and places
- [ ] Phase 4 — Itinerary
- [ ] Phase 5 — Budget and currencies
- [ ] Phase 6 — Robust offline support
- [ ] Phase 7 — Passport, settings and polish
- [ ] Phase 8 — Google Play release

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and the [CHANGELOG](CHANGELOG.md).

## License

[MIT](LICENSE). The Plus Jakarta Sans font is licensed under the
[SIL Open Font License](assets/fonts/OFL.txt).

## Data sources and attribution

Map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors.
Search by [Photon](https://photon.komoot.io/), points of interest via the
[Overpass API](https://overpass-api.de/), photos from
[Wikimedia Commons](https://commons.wikimedia.org/) (credited individually in the app).
