# The Adventures Of Quibar - AR Museum App

Aplicacion Flutter para exploracion tipo museo con experiencia AR gamificada.
El usuario escanea elementos, detecta especies/objetos, captura tarjetas y construye su coleccion local.

## Estado actual

- Proyecto activo con arquitectura por capas (core/data/domain/presentation)
- Persistencia local con Hive
- Reconocimiento de imagen con Google ML Kit (Image Labeling)
- Flujo principal funcional: Splash -> Menu -> Camara AR -> Coleccion

## Funcionalidades principales

- Splash con video y audio de ambientacion
- Pantalla de bienvenida con musica de fondo y configuracion basica
- Solicitud y manejo de permiso de camara
- Vista de camara con deteccion de objetos usando ML Kit
- Efectos de feedback: particulas, vibracion y audio de captura
- Guardado local de tarjetas capturadas
- Pantalla de coleccion con detalle de tarjeta y opcion de eliminar registro

## Objetos detectables actuales

Definidos en el modelo de museo:

- El Borrachito (Insectos)
- Martin Pescador (Aves)
- Garza Chica (Aves)

Referencia: lib/data/models/museum_object.dart

## Stack tecnico

- Flutter + Dart
- Provider para estado
- Hive para almacenamiento local
- camera + sensors_plus para experiencia AR basada en dispositivo
- google_mlkit_image_labeling para deteccion de etiquetas
- just_audio y vibration para feedback multimodal

Dependencias y versiones principales: pubspec.yaml

## Estructura del proyecto

```
lib/
	core/
		constants/
		services/
		theme/
	data/
		datasources/
		models/
		repositories/
	domain/
		entities/
		repositories/
		usecases/
	presentation/
		providers/
		screens/
		widgets/
	main.dart
```

## Requisitos

- Flutter SDK compatible con Dart 3.9.x
- Android Studio/Xcode segun plataforma objetivo
- Dispositivo o emulador con camara (para flujo AR)

## Como ejecutar

1. Instalar dependencias:

```bash
flutter pub get
```

2. (Opcional) regenerar codigo Hive si cambian modelos anotados:

```bash
dart run build_runner build --delete-conflicting-outputs
```

3. Ejecutar app:

```bash
flutter run
```

## Pruebas

Ejecutar pruebas Flutter:

```bash
flutter test
```

## Assets relevantes

- assets/Animales/
- assets/scan_reference/
- assets/sounds/
- Mascota/

## Notas de repositorio

- Se ignoran artefactos generados de build para mantener el repo limpio.
- Se excluyeron respaldos locales y archivos muy pesados del historial para evitar rechazos en GitHub.

## Roadmap sugerido

- Mejorar precision de deteccion con pipeline propio por especie
- Agregar mas objetos del museo y metadata educativa
- Incorporar telemetria local de sesiones y progreso
- Publicar guia de contribucion y convenciones de codigo