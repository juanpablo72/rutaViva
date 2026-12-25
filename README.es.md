# Ruta Viva

[![CI](https://github.com/juanpablo72/rutaViva/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/juanpablo72/rutaViva/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter)
![Plataforma](https://img.shields.io/badge/plataforma-Android-3DDC84?logo=android)
[![Licencia: MIT](https://img.shields.io/badge/licencia-MIT-blue.svg)](LICENSE)

*Read in English: [README.md](README.md)*

**Ruta Viva** es una app para planear viajes. Crea un viaje, guarda lugares desde un mapa,
organízalos en un cronograma por días, marca los lugares visitados como una lista de tareas y
controla el presupuesto en cualquier moneda, con o sin conexión.

> 🚧 **Estado:** Fase 1 (autenticación). Las funciones de abajo son el plan de la v1; mira la
> [hoja de ruta](#hoja-de-ruta).

## Funciones

- 🔐 Acceso con correo y Google, y eliminación de la cuenta desde la app
- 🧳 Viajes con búsqueda de destino, fechas, moneda base y presupuesto
- 🗺️ Mapa con búsqueda de sitios, esenciales cercanos (cafés, cajeros, farmacias…) y fotos de Wikimedia
- ✅ Lugares como lista de tareas: por visitar y visitados, sincronizados con el mapa
- 📅 Cronograma por días con reordenamiento y "ruta del día"
- 💸 Presupuesto multimoneda con tasas automáticas o manuales
- 🛂 Pasaporte: un sello por cada lugar visitado
- 📴 Offline primero: todo lo guardado funciona sin conexión
- 🌗 Tema claro y oscuro · 🇪🇸 español e 🇬🇧 inglés

## Capturas

_Llegan en la Fase 7._

## Tecnologías

| Tema | Elección |
|---|---|
| Framework | Flutter (Material 3 con `material_ui`) |
| Estado | Riverpod |
| Navegación | go_router |
| Backend | Firebase Auth, Cloud Firestore (persistencia offline), plan gratuito Spark |
| Mapa y lugares | flutter_map, OpenStreetMap, Photon, Overpass, Wikimedia |
| Idiomas | gen-l10n (ARB) |

Las decisiones de arquitectura están en [`docs/adr`](docs/adr).

## Arquitectura

```mermaid
flowchart LR
  subgraph Feature["Cada función (auth, trips, places, map, …)"]
    P[presentation<br/>widgets + providers de Riverpod] --> D[domain<br/>modelos + interfaces de repositorio]
    DA[data<br/>implementaciones de repositorio] --> D
  end
  DA --> FS[(Cloud Firestore<br/>caché offline)]
  DA --> FA[Firebase Auth]
  DA --> OSM[Servicios OSM<br/>Photon · Overpass · Wikimedia]
```

Los widgets nunca llaman a Firebase ni a HTTP directamente: hablan con providers, y los providers
con repositorios. Más detalle en `docs/ARCHITECTURE.md` _(próximamente)_ y
[`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md).

## Primeros pasos

### Requisitos

- Flutter estable (`flutter --version`) y Android Studio con un emulador
- Node.js (para la CLI de Firebase)
- Un proyecto de Firebase en el plan gratuito Spark

### Configuración

```bash
git clone https://github.com/juanpablo72/rutaViva.git
cd rutaViva
flutter pub get

# Firebase (una vez por equipo)
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=<id-de-tu-proyecto-firebase> --platforms=android
```

`flutterfire configure` crea `lib/firebase_options.dart` (se sube al repo) y
`android/app/google-services.json` (ignorado por Git; ver `android/app/google-services.json.example`).

Después activa los proveedores de acceso, registra tus huellas SHA y despliega las reglas de
Firestore: mira [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md) (en inglés).

_La clave del proveedor de mapas (`--dart-define`) se documenta en una fase posterior._

### Ejecutar

```bash
flutter run
```

### Probar

```bash
dart format .
flutter analyze
flutter test
```

### Compilar

_Las instrucciones del build de release llegan en la Fase 8 (`docs/RELEASE.md`)._

## Hoja de ruta

- [x] Fase 0 — Cimientos: tema, idiomas, navegación, CI
- [x] Fase 1 — Autenticación (correo y Google)
- [ ] Fase 2 — Viajes
- [ ] Fase 3 — Mapa y lugares
- [ ] Fase 4 — Cronograma
- [ ] Fase 5 — Presupuesto y monedas
- [ ] Fase 6 — Offline robusto
- [ ] Fase 7 — Pasaporte, ajustes y pulido
- [ ] Fase 8 — Publicación en Google Play

## Contribuir

Lee [CONTRIBUTING.md](CONTRIBUTING.md) y el [CHANGELOG](CHANGELOG.md).

## Licencia

[MIT](LICENSE). La fuente Plus Jakarta Sans usa la
[SIL Open Font License](assets/fonts/OFL.txt).

## Fuentes de datos y atribución

Datos del mapa © colaboradores de [OpenStreetMap](https://www.openstreetmap.org/copyright).
Búsqueda con [Photon](https://photon.komoot.io/), puntos de interés con la
[API de Overpass](https://overpass-api.de/) y fotos de
[Wikimedia Commons](https://commons.wikimedia.org/) (con crédito individual en la app).
