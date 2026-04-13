# The Adventures Of Quibar

Aplicacion Flutter de exploracion museografica con experiencia AR gamificada.
Escaneas objetos, detectas especies, capturas tarjetas y construyes una coleccion local.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.9-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-1f7a8c)
![Status](https://img.shields.io/badge/Status-Activo-2ea44f)
![License](https://img.shields.io/badge/License-Sin%20definir-lightgrey)

## Vista rapida

| Splash / carga | Menu principal | Mascota / UI visual |
| --- | --- | --- |
| ![Splash](Mascota/load-img.png) | ![Home](Mascota/home.png) | ![Mascota](Mascota/curioso.png) |

Nota: estas imagenes son assets del proyecto. Puedes reemplazarlas por capturas reales de dispositivo cuando quieras.

## Flujo del juego

Splash -> Welcome -> Camara AR -> Deteccion -> Captura -> Coleccion

## Tabla de funcionalidades

| Funcionalidad | Descripcion | Estado |
| --- | --- | --- |
| Splash multimedia | Inicio con video + audio y transicion a menu | Activo |
| Permiso de camara | Solicitud y manejo de estados denegado/permanente | Activo |
| Deteccion con ML Kit | Reconocimiento de etiquetas y matching por heuristicas | Activo |
| Feedback inmersivo | Particulas, audio y vibracion al capturar | Activo |
| Persistencia local | Guardado de tarjetas en Hive | Activo |
| Coleccion de tarjetas | Vista de tarjetas capturadas y detalle | Activo |
| Olvidar tarjeta | Eliminar registro para recapturar | Activo |

## Objetos detectables (actual)

- El Borrachito (Insectos)
- Martin Pescador (Aves)
- Garza Chica (Aves)

Definicion de objetos: `lib/data/models/museum_object.dart`.

## Arquitectura

Arquitectura en capas:

- `core`: constantes, tema, servicios base
- `data`: modelos, datasources y repositorios concretos
- `domain`: entidades, contratos y casos de uso
- `presentation`: providers, pantallas y widgets

Estructura resumida:

```text
lib/
  core/
  data/
  domain/
  presentation/
  main.dart
```

## Stack tecnico

- Flutter + Dart
- Provider
- Hive / Hive Flutter
- camera
- sensors_plus
- google_mlkit_image_labeling
- just_audio
- vibration

Dependencias completas: `pubspec.yaml`.

## Requisitos

- Flutter SDK compatible con Dart 3.9.x
- Android Studio y/o Xcode
- Dispositivo o emulador con camara para flujo AR

## Instalacion y ejecucion

1. Instalar dependencias:

```bash
flutter pub get
```

2. (Opcional) regenerar codigo anotado de Hive:

```bash
dart run build_runner build --delete-conflicting-outputs
```

3. Ejecutar app:

```bash
flutter run
```

## Pruebas

```bash
flutter test
```

## Contribucion

Las contribuciones son bienvenidas.

1. Haz fork del repo.
2. Crea una rama descriptiva (`feature/nueva-deteccion`, `fix/bug-camara`).
3. Realiza cambios pequenos y enfocados.
4. Ejecuta `flutter analyze` y `flutter test` antes de abrir PR.
5. Abre un Pull Request explicando:
   - Problema que resuelve
   - Solucion aplicada
   - Evidencia (capturas, video o logs)

Convencion sugerida de commits:

- `feat: ...`
- `fix: ...`
- `docs: ...`
- `refactor: ...`
- `chore: ...`

## Notas del repositorio

- Se ignoran artefactos generados de build para mantener historial limpio.
- Se excluyeron respaldos locales y binarios muy pesados para evitar rechazos de push en GitHub.

## Roadmap

- Mejorar precision de deteccion por especie (pipeline dedicado)
- Expandir catalogo de objetos con metadata educativa
- Agregar telemetria local de progreso
- Publicar CONTRIBUTING.md y plantilla de PR