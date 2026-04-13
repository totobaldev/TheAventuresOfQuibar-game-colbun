import 'dart:ui' show Size;
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../../data/models/museum_object.dart';

/// Servicio de reconocimiento de imágenes usando Google ML Kit
class ImageRecognitionService {
  static ImageRecognitionService? _instance;
  ImageLabeler? _imageLabeler;
  bool _isInitialized = false;
  
  /// Getter público para verificar si el servicio está inicializado
  bool get isInitialized => _isInitialized;

  ImageRecognitionService._();

  static ImageRecognitionService get instance {
    _instance ??= ImageRecognitionService._();
    return _instance!;
  }

  /// Inicializa el servicio de ML Kit
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Configurar el etiquetador de imágenes con umbral de confianza bajo
      // para capturar más etiquetas y luego filtrar por relevancia
      final options = ImageLabelerOptions(confidenceThreshold: 0.3);
      _imageLabeler = ImageLabeler(options: options);
      _isInitialized = true;
      debugPrint('✅ ML Kit ImageLabeler inicializado');
    } catch (e) {
      debugPrint('❌ Error inicializando ML Kit: $e');
    }
  }

  /// Procesa una imagen de la cámara y retorna el objeto detectado
  Future<MuseumObject?> detectObject(CameraImage cameraImage, CameraDescription camera) async {
    if (!_isInitialized || _imageLabeler == null) {
      debugPrint('⚠️ ML Kit no inicializado');
      return null;
    }

    try {
      // Convertir CameraImage a InputImage para ML Kit
      final inputImage = _convertCameraImage(cameraImage, camera);
      if (inputImage == null) {
        debugPrint('⚠️ No se pudo convertir la imagen');
        return null;
      }

      // Procesar la imagen con ML Kit
      final labels = await _imageLabeler!.processImage(inputImage);

      if (labels.isEmpty) {
        debugPrint('📷 No se detectaron etiquetas');
        return null;
      }

      // Log de etiquetas detectadas
      debugPrint('🏷️ Etiquetas detectadas:');
      for (final label in labels) {
        debugPrint('   - ${label.label} (${(label.confidence * 100).toStringAsFixed(1)}%)');
      }

      // Buscar coincidencia con los objetos del museo
      return _matchWithMuseumObjects(labels);
    } catch (e) {
      debugPrint('❌ Error en detección: $e');
      return null;
    }
  }

  /// Procesa una imagen desde bytes (para XFile/JPEG)
  Future<MuseumObject?> detectObjectFromBytes(Uint8List bytes) async {
    if (!_isInitialized || _imageLabeler == null) {
      debugPrint('⚠️ ML Kit no inicializado');
      return null;
    }

    try {
      // Crear InputImage directamente desde bytes JPEG
      // ML Kit puede decodificar imágenes JPEG automáticamente
      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: const Size(1920, 1080),
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.nv21,
          bytesPerRow: 1920,
        ),
      );

      final labels = await _imageLabeler!.processImage(inputImage);

      if (labels.isEmpty) {
        debugPrint('📷 No se detectaron etiquetas en la imagen');
        return null;
      }

      debugPrint('🏷️ Etiquetas detectadas:');
      for (final label in labels) {
        debugPrint('   - ${label.label} (${(label.confidence * 100).toStringAsFixed(1)}%)');
      }

      return _matchWithMuseumObjects(labels);
    } catch (e) {
      debugPrint('❌ Error procesando bytes: $e');
      return null;
    }
  }
  
  /// Procesa una imagen desde un archivo
  Future<MuseumObject?> detectObjectFromFile(String filePath) async {
    if (!_isInitialized || _imageLabeler == null) {
      debugPrint('⚠️ ML Kit no inicializado');
      return null;
    }

    try {
      // Crear InputImage desde el archivo - ML Kit maneja JPEG/PNG automáticamente
      final inputImage = InputImage.fromFilePath(filePath);

      final labels = await _imageLabeler!.processImage(inputImage);

      if (labels.isEmpty) {
        debugPrint('📷 No se detectaron etiquetas en la imagen');
        return null;
      }

      debugPrint('🏷️ Etiquetas detectadas:');
      for (final label in labels) {
        debugPrint('   - ${label.label} (${(label.confidence * 100).toStringAsFixed(1)}%)');
      }

      return _matchWithMuseumObjects(labels);
    } catch (e) {
      debugPrint('❌ Error procesando archivo: $e');
      return null;
    }
  }

  /// Convierte CameraImage a InputImage para ML Kit
  InputImage? _convertCameraImage(CameraImage cameraImage, CameraDescription camera) {
    try {
      // Determinar la rotación de la imagen
      final imageRotation = _getImageRotation(camera);

      // Determinar el formato de la imagen
      final format = _getInputImageFormat(cameraImage.format.group);
      if (format == null) {
        debugPrint('⚠️ Formato de imagen no soportado: ${cameraImage.format.group}');
        return null;
      }

      // Construir los bytes de la imagen
      final bytes = _concatenatePlanes(cameraImage.planes);

      // Crear metadata de la imagen
      final metadata = InputImageMetadata(
        size: Size(cameraImage.width.toDouble(), cameraImage.height.toDouble()),
        rotation: imageRotation,
        format: format,
        bytesPerRow: cameraImage.planes.first.bytesPerRow,
      );

      return InputImage.fromBytes(bytes: bytes, metadata: metadata);
    } catch (e) {
      debugPrint('❌ Error convirtiendo imagen: $e');
      return null;
    }
  }

  /// Concatena los planos de la imagen en un solo buffer
  Uint8List _concatenatePlanes(List<Plane> planes) {
    final allBytes = WriteBuffer();
    for (final plane in planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
  }

  /// Obtiene la rotación de la imagen según la cámara
  InputImageRotation _getImageRotation(CameraDescription camera) {
    final sensorOrientation = camera.sensorOrientation;
    switch (sensorOrientation) {
      case 0:
        return InputImageRotation.rotation0deg;
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  /// Convierte el formato de grupo de imagen al formato de ML Kit
  InputImageFormat? _getInputImageFormat(ImageFormatGroup group) {
    switch (group) {
      case ImageFormatGroup.nv21:
        return InputImageFormat.nv21;
      case ImageFormatGroup.yuv420:
        return InputImageFormat.yuv420;
      case ImageFormatGroup.bgra8888:
        return InputImageFormat.bgra8888;
      default:
        return null;
    }
  }

  /// Busca coincidencia entre las etiquetas detectadas y los objetos del museo
  /// Sistema de puntuación mejorado para diferenciar objetos similares
  MuseumObject? _matchWithMuseumObjects(List<ImageLabel> labels) {
    final availableObjects = MuseumObject.availableObjects;
    
    // Crear un mapa de puntuación para cada objeto
    Map<String, double> scores = {};
    
    // Analizar etiquetas para determinar categorías y características
    bool isBird = false;
    bool isInsect = false;
    bool hasBlue = false;
    bool hasOrange = false;
    bool hasWhite = false;
    bool hasBrown = false;
    bool hasBlack = false;
    
    for (final label in labels) {
      final l = label.label.toLowerCase();
      // Categorías
      if (l.contains('bird') || l.contains('ave') || l.contains('fowl')) {
        isBird = true;
      }
      if (l.contains('insect') || l.contains('bug') || l.contains('beetle') || l.contains('arthropod')) {
        isInsect = true;
      }
      // Colores clave para diferenciar
      if (l.contains('blue') || l.contains('turquoise') || l.contains('teal') || l.contains('azure') || l.contains('cyan')) {
        hasBlue = true;
      }
      if (l.contains('orange') || l.contains('amber') || l.contains('rust')) {
        hasOrange = true;
      }
      if (l.contains('white') || l.contains('cream') || l.contains('ivory')) {
        hasWhite = true;
      }
      if (l.contains('brown') || l.contains('tan') || l.contains('beige')) {
        hasBrown = true;
      }
      if (l.contains('black') || l.contains('dark')) {
        hasBlack = true;
      }
    }
    
    debugPrint('📋 Análisis: bird=$isBird, insect=$isInsect');
    debugPrint('   Colores: blue=$hasBlue, orange=$hasOrange, white=$hasWhite, brown=$hasBrown, black=$hasBlack');
    
    for (final obj in availableObjects) {
      double score = 0.0;
      
      // === BORRACHITO (Insecto) ===
      if (obj.id == 'borrachito') {
        // Si detecta insecto, dar muchos puntos
        if (isInsect) {
          score += 5.0;
          debugPrint('   + Borrachito: es insecto (+5)');
        }
        // Colores típicos del escarabajo
        if (hasBrown || hasBlack) {
          score += 2.0;
          debugPrint('   + Borrachito: color marrón/negro (+2)');
        }
        // Penalizar si es ave
        if (isBird) {
          score -= 10.0;
          debugPrint('   - Borrachito: es ave, no insecto (-10)');
        }
      }
      
      // === MARTÍN PESCADOR (Ave colorida azul/naranja) ===
      else if (obj.id == 'martin_pescador') {
        // Si detecta ave, dar puntos base
        if (isBird) {
          score += 3.0;
          debugPrint('   + Martín Pescador: es ave (+3)');
        }
        // El martín pescador es AZUL y NARANJA - muy distintivo
        if (hasBlue) {
          score += 5.0;
          debugPrint('   + Martín Pescador: tiene azul (+5)');
        }
        if (hasOrange) {
          score += 4.0;
          debugPrint('   + Martín Pescador: tiene naranja (+4)');
        }
        // Penalizar si es mayormente blanco (sería garza)
        if (hasWhite && !hasBlue && !hasOrange) {
          score -= 5.0;
          debugPrint('   - Martín Pescador: es blanco sin azul/naranja (-5)');
        }
        // Penalizar si es insecto
        if (isInsect) {
          score -= 10.0;
        }
      }
      
      // === GARZA CHICA (Ave blanca) ===
      else if (obj.id == 'garza_chica') {
        // Si detecta ave, dar puntos base
        if (isBird) {
          score += 3.0;
          debugPrint('   + Garza Chica: es ave (+3)');
        }
        // La garza es BLANCA - muy distintivo
        if (hasWhite) {
          score += 6.0;
          debugPrint('   + Garza Chica: es blanca (+6)');
        }
        // Penalizar si tiene colores del martín pescador
        if (hasBlue || hasOrange) {
          score -= 4.0;
          debugPrint('   - Garza Chica: tiene azul/naranja (es martín) (-4)');
        }
        // Penalizar si es insecto
        if (isInsect) {
          score -= 10.0;
        }
      }
      
      // Bonus adicional por etiquetas específicas exactas
      for (final label in labels) {
        final labelLower = label.label.toLowerCase();
        
        // Las primeras etiquetas en specificLabels son las más importantes
        for (int i = 0; i < obj.specificLabels.length && i < 5; i++) {
          final specific = obj.specificLabels[i].toLowerCase();
          
          if (labelLower == specific) {
            // Match exacto con etiqueta principal
            double bonus = (5 - i + 1).toDouble() * label.confidence * 3.0;
            score += bonus;
            debugPrint('   ★ ${obj.name}: match exacto "$labelLower" (+${bonus.toStringAsFixed(1)})');
          } else if (labelLower.contains(specific)) {
            double bonus = (5 - i).toDouble() * label.confidence;
            score += bonus;
            debugPrint('   ☆ ${obj.name}: match parcial "$labelLower" ~ "$specific" (+${bonus.toStringAsFixed(1)})');
          }
        }
      }
      
      if (score > 0) {
        scores[obj.id] = score;
        debugPrint('📊 ${obj.name}: SCORE FINAL = ${score.toStringAsFixed(2)}');
      }
    }
    
    // Si no hay coincidencias positivas, retornar null
    if (scores.isEmpty || scores.values.every((s) => s <= 0)) {
      debugPrint('❌ No se encontraron coincidencias positivas');
      return null;
    }
    
    // Encontrar el objeto con mayor puntuación
    String? bestMatchId;
    double bestScore = 0.0;
    
    scores.forEach((id, score) {
      if (score > bestScore) {
        bestScore = score;
        bestMatchId = id;
      }
    });
    
    // Umbral mínimo para detectar
    if (bestMatchId != null && bestScore >= 2.0) {
      final matchedObject = MuseumObject.findById(bestMatchId!);
      debugPrint('🎯 DETECTADO: ${matchedObject?.name} (score: ${bestScore.toStringAsFixed(2)})');
      return matchedObject;
    }
    
    debugPrint('⚠️ Score insuficiente: ${bestScore.toStringAsFixed(2)} < 2.0');
    return null;
  }

  /// Libera recursos
  void dispose() {
    _imageLabeler?.close();
    _imageLabeler = null;
    _isInitialized = false;
  }
}
