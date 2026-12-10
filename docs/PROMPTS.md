# Ruta Viva — Prompts por fase para Claude Code

Cómo usar este archivo:

1. Copia `CLAUDE.md` a la **raíz** del repositorio y este archivo a `docs/PROMPTS.md`.
2. Abre una terminal en la carpeta del proyecto y ejecuta `claude`.
3. Pega el **Prompt de arranque** y después **una fase a la vez**. No pases a la siguiente fase hasta revisar y aprobar la anterior (haz el merge del PR en GitHub y vuelve a pegar el siguiente prompt).
4. Cuando Claude Code te pida "pasos manuales" (consola de Firebase, huellas SHA, keystore), hazlos y responde "listo" o pega el error que te salga.

---

## Prompt de arranque (pegar primero)

```
Lee completo CLAUDE.md y docs/PROMPTS.md. Eres el ingeniero móvil senior de este
proyecto y yo soy principiante en Flutter y Firebase, así que explica brevemente
tus decisiones y dime con detalle cualquier paso manual que me toque a mí.

Confirma en 10 líneas como máximo: (1) qué entendiste del proyecto, (2) el package
id de Android que tiene el proyecto ahora (lo lees del archivo de Gradle), (3) el
estado del repositorio Git (ramas, remoto), (4) las dudas que tengas antes de
empezar. No escribas código todavía. Espera mi aprobación para iniciar la Fase 0.
```

---

## Fase 0 — Cimientos del proyecto

**Rama:** `chore/project-bootstrap` (desde `develop`)

```
Fase 0: cimientos del proyecto. Sigue CLAUDE.md al pie de la letra.

Tareas
1. Git: verifica el remoto. Crea `main` y `develop` si no existen y súbelas.
   Trabaja en `chore/project-bootstrap`. Configura .gitignore (keystores,
   key.properties, google-services.json, claves, archivos de entorno) y agrega
   `android/app/google-services.json.example`.
2. Estructura de carpetas feature-first de la sección 3 (carpetas con un archivo
   mínimo donde haga falta, sin código muerto).
3. Dependencias base con `flutter pub add` (versiones actuales): riverpod, go_router,
   firebase_core, firebase_auth, cloud_firestore, intl, flutter_localizations,
   shared_preferences, connectivity_plus. Habilita analysis_options con flutter_lints.
4. Tema Aurora completo (claro y oscuro) en core/theme: colores de CLAUDE.md,
   degradado hero, tipografía con la fuente incluida en assets/fonts (nada de
   google_fonts en runtime), radios, elevaciones y transiciones. Crea un
   `docs/DESIGN_SYSTEM.md` con la tabla de contraste verificada.
5. Localización con gen-l10n: app_en.arb y app_es.arb, selector de idioma
   "sistema / español / inglés" guardado en shared_preferences, preparado para
   agregar más idiomas.
6. go_router con un shell de prueba y pantallas placeholder con el tema aplicado
   (splash, login vacío, home vacío) para verificar claro/oscuro y es/en.
7. Firebase: dime exactamente cómo ejecutar `flutterfire configure` para el
   proyecto que ya creé y qué debo comprobar en la consola. Inicializa Firebase en
   main con persistencia offline de Firestore habilitada. Si falta el archivo de
   configuración, detente y dame los pasos manuales.
8. CI de GitHub Actions (formato, analyze, test), plantilla de PR, plantillas de
   issues, LICENSE MIT, CONTRIBUTING.md, CHANGELOG.md (Keep a Changelog),
   README.md y README.es.md iniciales (con la estructura final, aunque con
   secciones por completar) y docs/adr/0001 con las decisiones principales.
9. Un par de tests reales (por ejemplo del tema y del cambio de idioma).

Criterios de aceptación
- La app corre en el emulador y muestra las pantallas placeholder con el tema
  Aurora en claro y oscuro, en español e inglés.
- `dart format`, `flutter analyze` y `flutter test` sin errores. CI en verde.
- Cero textos escritos a mano en la UI.
- Al final entrega el reporte de la sección 8.6 de CLAUDE.md y abre el PR hacia
  `develop` con commits convencionales.
```

---

## Fase 1 — Autenticación (correo y Google)

**Rama:** `feature/auth-firebase`

```
Fase 1: autenticación con Firebase. Parte de `develop` actualizado.

Tareas
1. Registro, inicio de sesión y recuperación de contraseña con correo y contraseña.
2. Google Sign-In. IMPORTANTE: la API de google_sign_in y su integración con
   firebase_auth cambió en versiones recientes. Lee la documentación vigente de
   FlutterFire y del paquete antes de implementar, y no uses ejemplos antiguos.
3. Pantalla de login/registro memorable, inspirada en una tarjeta blanca redondeada
   sobre un encabezado con el degradado hero y una ilustración o forma decorativa
   (sin copiar ninguna app existente). Animaciones suaves, validación de campos
   en vivo, mostrar/ocultar contraseña, estados de carga.
4. Gate de autenticación en go_router (redirige según la sesión). La sesión debe
   persistir y funcionar al abrir la app sin conexión.
5. Al primer ingreso crea el documento `users/{uid}`.
6. Cerrar sesión y **eliminar cuenta dentro de la app** (Google Play lo exige a
   las apps que permiten crear cuentas). Maneja el caso de "reautenticación
   requerida" y borra también los datos del usuario en Firestore.
7. Mensajes de error traducidos a es/en para los códigos de FirebaseAuth más
   comunes (credenciales incorrectas, correo en uso, red, demasiados intentos).
8. Crea `firestore.rules` v1 (solo `users/{uid}/**` para su dueño, todo lo demás
   denegado) y documenta cómo desplegarlas.
9. Tests: validadores, mapeo de errores, y el repositorio de auth con fakes.

Pasos manuales para mí (dame instrucciones clic por clic)
- Activar los proveedores "Correo/contraseña" y "Google" en Firebase Authentication.
- Obtener las huellas SHA-1 y SHA-256 de debug (comando exacto para mi sistema
  operativo) y registrarlas en Firebase; volver a descargar google-services.json.
- Recordarme que más adelante debo agregar también las huellas de release y la
  de "Play App Signing" cuando publique.
- Desplegar las reglas de Firestore.

Criterios de aceptación
- Puedo registrarme, cerrar sesión, iniciar con correo y con Google, recuperar la
  contraseña y eliminar mi cuenta.
- Cerrar y abrir la app sin internet mantiene mi sesión.
- Analyze, tests y CI en verde. Docs y CHANGELOG actualizados. PR abierto.
```

---

## Fase 2 — Viajes

**Rama:** `feature/trips-crud`

```
Fase 2: viajes (el corazón de la organización). Parte de `develop` actualizado.

Tareas
1. Modelo Trip, repositorio (interfaz + implementación Firestore) y providers según
   la sección 4 de CLAUDE.md. Escrituras y lecturas deben funcionar sin conexión
   (la persistencia de Firestore pone las escrituras en cola).
2. Home: lista de viajes en tarjetas hero con destino, fechas, cuenta regresiva
   ("Faltan 12 días", "En curso: día 3", "Finalizado") y barra de progreso de
   lugares visitados (por ahora puede ser 0). Estado vacío ilustrado con CTA
   "Planear mi primer viaje". Skeletons de carga.
3. Crear/editar viaje: nombre, **destino con búsqueda y autocompletado usando
   Photon** (detrás de una interfaz GeocodingRepository, con debounce, User-Agent
   propio y caché), rango de fechas, moneda base (selector de TODAS las monedas
   ISO 4217 con búsqueda: al menos VES, COP, USD, EUR, y que se pueda agregar
   cualquiera), presupuesto total (guardado en unidades menores enteras).
4. Eliminar viaje con confirmación, borrando también sus subcolecciones.
5. Pantalla del viaje con barra de navegación inferior: Plan, Lugares, Mapa,
   Presupuesto (las pestañas pueden ser placeholders con estado vacío bonito;
   se llenan en las fases siguientes).
6. Utilidades en core/utils con tests: formateo de dinero por moneda (decimales
   correctos), conversión a unidades menores, cálculo de días del viaje.
7. Actualiza docs/DATA_MODEL.md y agrega el ADR sobre "dinero en unidades menores".

Criterios de aceptación
- Creo, edito y borro viajes; el destino se busca con autocompletado.
- Sin internet puedo ver, crear y editar viajes (el destino se escribe a mano si no
  hay red, con aviso claro).
- Tests de dinero y fechas, analyze y CI en verde. PR abierto.
```

---

## Fase 3 — Mapa y lugares

**Rama:** `feature/places-map`

```
Fase 3: mapa y lugares. Es la fase más importante, hazla con calidad.

Tareas
1. Mapa con flutter_map. Toda la configuración de tiles (URL, proveedor, clave
   por --dart-define, User-Agent) en core/config, con OSM público solo para
   desarrollo (ver "etiqueta de servicios externos" en CLAUDE.md). Atribución
   visible. Cámara inicial centrada en el destino del viaje.
2. Búsqueda de sitios: barra con autocompletado (Photon, sesgada a la ubicación
   del viaje), resultados con nombre, tipo y dirección. Verifica qué idiomas
   admite Photon y usa el idioma de la app o el predeterminado.
3. Al tocar un resultado o un punto del mapa: bottom sheet arrastrable con foto,
   nombre, categoría, dirección, distancia al destino y botón "Guardar en mi viaje".
4. Fotos: obtén la imagen vía Wikipedia/Wikidata/Commons a partir de las etiquetas
   OSM del lugar (verifica si Photon las trae o consúltalas con Overpass o
   Nominatim `extratags`). Guarda URL, autor y licencia. Al guardar el lugar,
   precarga la foto en el CacheManager propio para que esté offline. Si no hay
   foto, placeholder con degradado e ícono de categoría.
5. Pines: "planificado" (primario + marcador) y "visitado" (verde fuerte + check),
   borde blanco, según CLAUDE.md. Cambian de color al marcar como visitado.
6. Chips de esenciales sobre el mapa: Café, Restaurante, Farmacia, Cajero,
   Hospital, Supermercado, Transporte (Overpass, radio y límite acotados, caché).
   Los resultados se pueden guardar al viaje como cualquier lugar.
7. Pestaña Lugares estilo lista de tareas: secciones "Por visitar" y "Visitados",
   casilla para marcar visitado (con animación sutil por ahora), swipe para
   eliminar o editar notas, filtros por categoría, ordenar por distancia o fecha.
   Sincronizada con el mapa (tocar un lugar en la lista centra el mapa).
8. Permiso de ubicación solo en primer plano y de forma opcional ("Mi ubicación");
   la app debe funcionar bien si el usuario lo niega.
9. Tests: parseo de respuestas de Photon y Overpass (con fixtures), repositorio de
   lugares, cambio de estado.

Criterios de aceptación
- Busco "Museo del Oro" y "Museo Botero", los guardo, aparecen como pines
  planificados con foto; al marcarlos visitados el pin pasa a verde con check.
- Con internet apagado veo mis lugares guardados con sus fotos y los tiles ya
  vistos del mapa.
- Respeta debounce, caché y User-Agent. Analyze, tests y CI en verde. PR abierto.
```

---

## Fase 4 — Cronograma (itinerario)

**Rama:** `feature/itinerary`

```
Fase 4: cronograma por días.

Tareas
1. Pestaña Plan: chips de días generados desde las fechas del viaje y línea de
   tiempo vertical de actividades del día seleccionado.
2. Crear actividad desde un lugar guardado o como actividad libre (título, hora,
   duración, notas). Editar y eliminar.
3. Reordenar arrastrando dentro del día y mover una actividad a otro día.
4. Marcar actividad como hecha; si tiene un lugar asociado, ofrece marcar ese lugar
   como visitado (un solo toque).
5. "Ruta del día": en el mapa, línea punteada que une las actividades del día en
   orden con distancia total aproximada (fórmula de Haversine, sin servicios de
   rutas externos). Botón en la pestaña Plan para verla en el mapa.
6. Resumen del día (n.º de actividades, distancia estimada, tiempo ocupado).
7. Tests de ordenamiento, cálculo de distancia y cambio de día. Docs y CHANGELOG.

Criterios de aceptación
- Armo un itinerario de 3 días con lugares guardados, lo reordeno y veo la ruta
  del día sobre el mapa. Todo funciona sin conexión.
```

---

## Fase 5 — Presupuesto y monedas

**Rama:** `feature/budget`

```
Fase 5: presupuesto con múltiples monedas.

Tareas
1. Pestaña Presupuesto: anillo (donut) de gastado vs. restante en la moneda base,
   total, desglose por categoría (comida, transporte, hospedaje, entradas,
   compras, otros) y sugerencia de gasto diario según los días restantes.
2. Registrar gasto en cualquier moneda ISO 4217: monto, moneda, categoría, fecha,
   nota, lugar opcional. Guardar amountMinor, currency, rateToBase, rateSource,
   rateDate y baseAmountMinor (ver modelo de datos).
3. Tasas de cambio: servicio detrás de una interfaz, con API gratuita sin clave
   (verifica que cubra VES y COP y revisa sus términos de uso; propón alternativa
   si no cumple), caché local con fecha, y uso de la última tasa guardada si no
   hay conexión. El usuario puede editar la tasa a mano (rateSource = manual),
   algo esencial para monedas con varias tasas como el bolívar.
4. Alertas visuales al llegar al 80 % y al 100 % del presupuesto.
5. Editar y eliminar gastos; lista agrupada por día.
6. Tests exhaustivos de redondeo, conversión, totales y casos extremos (monedas
   sin decimales, montos grandes, tasa manual).

Criterios de aceptación
- Con un viaje en COP registro un gasto en USD y otro en VES con tasa manual, y los
  totales y el anillo son correctos. Sin internet puedo registrar gastos usando la
  última tasa guardada.
```

---

## Fase 6 — Offline robusto

**Rama:** `feature/offline-support`

```
Fase 6: experiencia offline de primera clase.

Tareas
1. Verifica los términos del proveedor de tiles de producción y decide con un ADR:
   descarga de región completa o solo caché pasivo (ver CLAUDE.md sección 2).
2. Si es posible, "Descargar mapa del viaje": región alrededor del destino y los
   lugares guardados, con estimación de tamaño y de cantidad de tiles, límites
   razonables, barra de progreso, pausa/cancelar y borrado. Con flutter_map_tile_caching.
3. Banner discreto de estado sin conexión y reintentos amables. Búsqueda, esenciales
   y tasas de cambio degradan con elegancia sin red (buscar dentro de mis lugares
   guardados, mostrar últimos resultados en caché y explicar qué falta).
4. Ajustes de almacenamiento: tamaño de caché de mapas y fotos, botón para limpiar.
5. Comprobación de que las fotos de lugares guardados persisten offline durante todo
   el viaje (política de caché larga).
6. Lista de prueba manual en modo avión en docs/ (qué debe funcionar y qué no).
7. Tests de la lógica de caché y de los estados de conectividad.

Criterios de aceptación
- En modo avión puedo abrir mi viaje, ver cronograma, lugares con fotos, presupuesto,
  el mapa de la zona descargada y registrar gastos o marcar visitados; al volver la
  red todo se sincroniza.
```

---

## Fase 7 — Pasaporte, ajustes y pulido

**Rama:** `feature/passport-and-polish`

```
Fase 7: lo que hace que la app destaque.

Tareas
1. Pasaporte: pantalla con un sello por cada lugar visitado, agrupados por viaje.
   Al marcar visitado, animación de sello estampándose con vibración háptica
   (respetando "reducir movimiento"). Estadísticas: lugares visitados, viajes,
   gasto total aproximado.
2. Onboarding de 3 pantallas (solo la primera vez) con animaciones propias.
3. Ajustes: idioma, tema, acerca de (versión, licencias con showLicensePage,
   atribuciones de OpenStreetMap, Photon, Overpass y Wikimedia), política de
   privacidad, cerrar sesión, eliminar cuenta y borrar cachés.
4. Microinteracciones: transiciones Hero, rebote en pines, skeletons, estados
   vacíos ilustrados, ripple coherente. Nada gratuito: cada animación tiene un
   propósito.
5. Accesibilidad: TalkBack, etiquetas semánticas, escala de texto al 200 %,
   objetivos táctiles de 48 dp, contraste verificado. Pasada de rendimiento
   (listas largas, mapa con muchos pines, tamaño de imágenes).
6. Ícono adaptativo y splash screen con la identidad Aurora
   (flutter_launcher_icons y flutter_native_splash). Propón el diseño del ícono.
7. Pantallazos de la app para el README (dime cómo capturarlos de forma
   consistente) y actualización completa de README.md / README.es.md.

Criterios de aceptación
- Un revisor técnico puede clonar el repo, seguir el README, correr la app y ver
  una experiencia pulida en claro y oscuro, es y en, con y sin conexión.
```

---

## Fase 8 — Publicación en Google Play

**Rama:** `release/1.0.0`

```
Fase 8: preparar la versión 1.0.0 para Google Play.

Tareas
1. Versión (pubspec) y CHANGELOG 1.0.0. Configuración de firma de release con
   key.properties (git-ignorado) y guía para que YO genere el keystore y lo respalde
   (nunca lo subas al repo). Revisa R8/ProGuard y permisos del manifiesto
   (solo los necesarios).
2. Comando exacto para el App Bundle con las claves por --dart-define:
   `flutter build appbundle --release ...`. Verifica que el build release funcione
   y que mapa, Firebase y Google Sign-In funcionen en release.
3. Recuerda registrar en Firebase las huellas SHA-1/SHA-256 de release y de
   Play App Signing, y restringir la API key en Google Cloud Console por paquete
   y huella.
4. docs/RELEASE.md con la lista de verificación de Play Console, actualizada con los
   requisitos VIGENTES (busca la documentación oficial, no uses memoria): nivel de
   API objetivo, formulario de seguridad de datos (correo, ID de usuario,
   ubicación enviada a servicios de terceros como Photon y Overpass), cuestionario
   de clasificación de contenido, URL de política de privacidad y de eliminación
   de cuenta, y las pruebas cerradas obligatorias para cuentas personales nuevas
   (número de testers y días).
5. docs/PRIVACY_POLICY.md real y precisa para esta app, lista para publicar en
   GitHub Pages, en español e inglés.
6. Textos de la ficha de Play (título, descripción corta y larga) en es y en,
   lista de capturas, ícono de 512 px y gráfico de funciones.
7. Plan de prueba cerrada: texto para invitar testers y cómo reunirlos.
8. Si todo está aprobado: merge a `main`, tag `v1.0.0`, GitHub Release con notas.

Criterios de aceptación
- Tengo un .aab firmado, la ficha completa lista para pegar en Play Console, la
  política de privacidad publicada y una lista clara de lo que me falta hacer yo.
```

---

## Prompts de apoyo (úsalos cuando haga falta)

**Revisión de código antes de abrir el PR**
```
Revisa los cambios de esta rama como un revisor senior: bugs, estados sin manejar
(carga/vacío/error/offline), textos sin traducir, problemas de accesibilidad,
fugas de recursos, consultas innecesarias a servicios externos y mensajes de commit
que no sigan Conventional Commits. Dame la lista priorizada y corrige lo importante.
```

**Algo falla**
```
Esto falla: <pega el error o describe qué pasa>. Investiga la causa raíz antes de
cambiar código, explícame en simple qué estaba mal, corrígelo con un test que lo
reproduzca si es posible y cuéntame cómo evitarlo en el futuro.
```

**Actualizar dependencias**
```
Revisa dependencias desactualizadas (`flutter pub outdated`). Actualiza en una rama
`chore/update-dependencies` en lotes pequeños, lee los changelogs de los cambios
mayores, corre analyze y tests tras cada lote y resúmeme los riesgos.
```
