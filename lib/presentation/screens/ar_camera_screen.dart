import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/image_recognition_service.dart';
import '../../data/models/museum_object.dart';
import '../providers/ar_card_provider.dart';
import 'card_collection_screen.dart';
import '../widgets/particle_system.dart';

/// Clase para textos flotantes estilo WoW
class FloatingText {
  final String text;
  final Color color;
  final Offset position;
  final DateTime createdAt;
  final bool isDetection;
  final bool isSaved; // Para texto de "Tarjeta guardada"
  
  FloatingText({
    required this.text,
    required this.color,
    required this.position,
    this.isDetection = false,
    this.isSaved = false,
  }) : createdAt = DateTime.now();
  
  double get age => DateTime.now().difference(createdAt).inMilliseconds / 1000.0;
  bool get isExpired => age > (isSaved ? 3.0 : 2.5); // Los de guardado duran más
}

/// Pantalla principal con cámara AR real y detección de objetos
class ARCameraScreen extends StatefulWidget {
  final bool sfxEnabled;
  const ARCameraScreen({super.key, this.sfxEnabled = true});

  @override
  State<ARCameraScreen> createState() => _ARCameraScreenState();
}

class _ARCameraScreenState extends State<ARCameraScreen> with WidgetsBindingObserver, TickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isCapturing = false;
  
  // Estado de detección y captura
  MuseumObject? _detectedObject;
  bool _isCardVisible = false;
  bool _isCardCaptured = false;
  bool _isAnimatingToBook = false;
  bool _isShowingDetail = false; // Muestra la tarjeta en detalle (sin rotar)
  bool _lastCardWasNew = false; // Para saber si mostrar mensaje de nueva o duplicada
  bool _showExplosion = false; // Trigger for explosion particles
  
  // Textos flotantes tipo WoW
  final List<FloatingText> _floatingTexts = [];
  
  // Posición AR de la tarjeta (coordenadas fijas en el "mundo")
  Offset _arCardWorldPosition = Offset.zero;
  double _arCardScale = 1.0;
  
  // Sensores para AR - posición del teléfono en el espacio
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  double _phoneRotationX = 0.0; // Rotación horizontal (izquierda-derecha)
  double _phoneRotationY = 0.0; // Rotación vertical (arriba-abajo)
  
  // Posición donde se "ancló" la tarjeta en el mundo
  double _cardAnchorRotationX = 0.0;
  double _cardAnchorRotationY = 0.0;
  
  // Animaciones
  late AnimationController _cardAppearController;
  late AnimationController _cardBounceController;
  late AnimationController _cardToBookController;
  late AnimationController _pulseController;
  late AnimationController _card3DRotationController;
  late AnimationController _cardSelfSpinController;
  
  late Animation<double> _cardScaleAnimation;
  late Animation<double> _cardBounceAnimation;
  late Animation<Offset> _cardPositionAnimation;
  late Animation<double> _cardSizeAnimation;
  late Animation<double> _cardSelfSpinAnimation;
  
  // Animación de zoom para mostrar detalle
  late AnimationController _detailZoomController;
  late Animation<double> _detailZoomAnimation;
  
  // Audio
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // Posición del botón del libro (se calcula después del build)
  final GlobalKey _bookButtonKey = GlobalKey();
  Offset _bookButtonPosition = Offset.zero;
  
  // Servicio de reconocimiento de imágenes
  final ImageRecognitionService _recognitionService = ImageRecognitionService.instance;
  
  // Timer para limpiar textos flotantes
  Timer? _floatingTextTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _initializeAnimations();
    _initializeGyroscope();
    _initializeMLKit();
    _startFloatingTextTimer();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ARCardProvider>().initialize();
      _updateBookButtonPosition();
    });
  }
  
  /// Timer para limpiar textos flotantes expirados
  void _startFloatingTextTimer() {
    _floatingTextTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_floatingTexts.isNotEmpty) {
        setState(() {
          _floatingTexts.removeWhere((text) => text.isExpired);
        });
      }
    });
  }
  
  /// Agrega un texto flotante estilo WoW
  void _addFloatingText(String text, Color color, {bool isDetection = false, bool isSaved = false}) {
    final screenSize = MediaQuery.of(context).size;
    final random = math.Random();
    
    // Posición: guardado en centro, detección más arriba
    final position = Offset(
      screenSize.width / 2 + (random.nextDouble() - 0.5) * (isSaved ? 50 : 100),
      isSaved ? screenSize.height * 0.4 : screenSize.height * 0.25 + (random.nextDouble() - 0.5) * 50,
    );
    
    setState(() {
      _floatingTexts.add(FloatingText(
        text: text,
        color: color,
        position: position,
        isDetection: isDetection,
        isSaved: isSaved,
      ));
    });
  }
  
  /// Inicializa el servicio de ML Kit
  Future<void> _initializeMLKit() async {
    await _recognitionService.initialize();
  }
  
  /// Inicializa el giroscopio para tracking AR
  void _initializeGyroscope() {
    _gyroscopeSubscription = gyroscopeEventStream().listen((GyroscopeEvent event) {
      if (!mounted) return;
      
      // Acumular rotación del teléfono
      // event.x = rotación alrededor del eje X (arriba/abajo)
      // event.y = rotación alrededor del eje Y (izquierda/derecha)
      setState(() {
        _phoneRotationX += event.y * 0.05; // Sensibilidad ajustada
        _phoneRotationY += event.x * 0.05;
        
        // Limitar rotación para evitar valores extremos
        _phoneRotationX = _phoneRotationX.clamp(-3.0, 3.0);
        _phoneRotationY = _phoneRotationY.clamp(-3.0, 3.0);
      });
    });
  }

  void _initializeAnimations() {
    // Animación de aparición de la tarjeta
    _cardAppearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _cardScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardAppearController, curve: Curves.elasticOut),
    );
    
    // Animación de rebote/flotación vertical
    _cardBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    _cardBounceAnimation = Tween<double>(begin: -15, end: 15).animate(
      CurvedAnimation(parent: _cardBounceController, curve: Curves.easeInOut),
    );
    
    // Animación de rotación 3D continua
    _card3DRotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
    
    // Animación de movimiento hacia el libro
    _cardToBookController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    
    // Animación de pulso para el botón de captura
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    // Animación de giro de la tarjeta sobre sí misma (flip 3D)
    _cardSelfSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
    
    _cardSelfSpinAnimation = Tween<double>(begin: 0.0, end: math.pi).animate(
      CurvedAnimation(parent: _cardSelfSpinController, curve: Curves.linear),
    );
    
    // Animación de zoom para mostrar detalle de la tarjeta
    _detailZoomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    _detailZoomAnimation = Tween<double>(begin: 1.0, end: 1.8).animate(
      CurvedAnimation(parent: _detailZoomController, curve: Curves.easeOutBack),
    );
  }

  void _updateBookButtonPosition() {
    final RenderBox? renderBox = _bookButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      _bookButtonPosition = renderBox.localToGlobal(Offset.zero);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _floatingTextTimer?.cancel();
    _gyroscopeSubscription?.cancel();
    _cameraController?.dispose();
    _cardAppearController.dispose();
    _cardBounceController.dispose();
    _cardToBookController.dispose();
    _pulseController.dispose();
    _card3DRotationController.dispose();
    _cardSelfSpinController.dispose();
    _detailZoomController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        final backCamera = _cameras!.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => _cameras!.first,
        );

        _cameraController = CameraController(
          backCamera,
          ResolutionPreset.high, // Alta resolución sin zoom
          enableAudio: false,
        );

        await _cameraController!.initialize();
        
        // Usar zoom mínimo (cámara normal, sin zoom)
        final minZoom = await _cameraController!.getMinZoomLevel();
        await _cameraController!.setZoomLevel(minZoom);
        
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      }
    } catch (e) {
      debugPrint('Error inicializando cámara: $e');
    }
  }

  /// Intenta detectar un objeto del museo
  /// Sistema de detección basado en ML Kit (reconocimiento de imágenes)
  Future<void> _detectAndCapture() async {
    // Si está capturando o animando, no hacer nada
    if (_isCapturing || _isAnimatingToBook) return;
    
    // Si la cámara no está lista, no hacer nada
    if (!_isCameraInitialized || _cameraController == null) return;
    
    // Si hay una tarjeta visible y NO está en modo detalle, cerrarla primero
    if (_isCardVisible && !_isShowingDetail) {
      setState(() {
        _isCardVisible = false;
        _detectedObject = null;
      });
      _cardAppearController.reset();
      // Pequeña pausa antes de capturar de nuevo
      await Future.delayed(const Duration(milliseconds: 100));
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      // Vibración de feedback
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 100);
      }

      // Capturar imagen de la cámara
      final XFile imageFile = await _cameraController!.takePicture();
      
      // Usar ML Kit para detectar el objeto
      MuseumObject? detectedObject;
      
      if (_recognitionService.isInitialized) {
        // Usar el path del archivo para mejor compatibilidad
        detectedObject = await _recognitionService.detectObjectFromFile(imageFile.path);
        debugPrint('ML Kit detection result: ${detectedObject?.name ?? "ninguno"}');
      } else {
        // Fallback: usar detección por orientación si ML Kit no está disponible
        debugPrint('ML Kit no inicializado, usando fallback por orientación');
        detectedObject = _detectObjectByOrientation();
      }
      
      if (detectedObject != null && MuseumObject.availableObjects.isNotEmpty) {
        // Calcular posición AR donde "aparece" el objeto
        final screenSize = MediaQuery.of(context).size;
        
        // La tarjeta aparece en el centro de la pantalla actual
        _arCardWorldPosition = Offset(
          screenSize.width / 2,
          screenSize.height * 0.45,
        );
        
        // Guardar la rotación actual del teléfono como "ancla"
        _cardAnchorRotationX = _phoneRotationX;
        _cardAnchorRotationY = _phoneRotationY;
        
        // Escala basada en "distancia" simulada
        final random = math.Random();
        _arCardScale = 0.9 + random.nextDouble() * 0.2;
        
        // Agregar texto flotante estilo WoW
        _addFloatingText(
          '¡${detectedObject.name} descubierto!',
          AppTheme.primaryYellow,
          isDetection: true,
        );
        
        setState(() {
          _detectedObject = detectedObject;
          _isCardVisible = true;
          _isCapturing = false;
        });
        
        // Reproducir sonido de detección
        _playSound('assets/sounds/detect.mp3');
        
        // Iniciar animación de aparición
        _cardAppearController.forward(from: 0);
        
        // Vibración de éxito
        if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate(duration: 200);
        }
        
        return;
      }
      
      // No se detectó ningún objeto conocido
      setState(() {
        _isCapturing = false;
      });
      
      // Texto flotante de no encontrado
      _addFloatingText('Energía desconocida...', Colors.grey);
      
      // Vibración de "no encontrado"
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 50, 50, 50]);
      }
    } catch (e) {
      debugPrint('Error en detección: $e');
      setState(() {
        _isCapturing = false;
      });
    }
  }
  
  /// Detecta el objeto basándose en la orientación del dispositivo
  /// Cada criatura está "ubicada" en una zona diferente del espacio
  MuseumObject? _detectObjectByOrientation() {
    final objects = MuseumObject.availableObjects;
    if (objects.isEmpty) return null;
    
    // Dividir el espacio en zonas según la rotación del teléfono
    // Usamos la rotación X (izquierda-derecha) para determinar la zona
    
    // Normalizar la rotación a un valor entre 0 y 1
    final normalizedRotation = ((_phoneRotationX + 3.0) / 6.0).clamp(0.0, 1.0);
    
    // Determinar el índice del objeto basado en la zona
    // Cada objeto tiene una "zona" asignada
    final zoneSize = 1.0 / objects.length;
    int objectIndex = (normalizedRotation / zoneSize).floor();
    objectIndex = objectIndex.clamp(0, objects.length - 1);
    
    return objects[objectIndex];
  }

  /// Muestra la tarjeta en detalle (primer tap)
  Future<void> _showCardDetail() async {
    if (_isShowingDetail || _isCardCaptured || _isAnimatingToBook || _detectedObject == null) return;
    
    // Vibración suave
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 50);
    }
    
    setState(() {
      _isShowingDetail = true;
    });
    
    // Pausar la rotación
    _cardSelfSpinController.stop();
    
    // Animar zoom hacia la pantalla
    await _detailZoomController.forward(from: 0);
  }
  
  /// Guarda la tarjeta en la colección (segundo tap - desde detalle)
  Future<void> _saveCard() async {
    if (_isCardCaptured || _isAnimatingToBook || _detectedObject == null) return;
    
    final objectName = _detectedObject!.name;
    final objectImagePath = _detectedObject!.cardImagePath;
    
    setState(() {
      _isCardCaptured = true;
      _isAnimatingToBook = true;
      _isShowingDetail = false;
    });
    
    try {
      // Vibración de captura
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 200);
      }
      
      // Reproducir sonido de captura
      _playSound('assets/sounds/capture.mp3');

      // Trigger Explosion
      setState(() {
          _showExplosion = true;
      });
      Future.delayed(const Duration(seconds: 1), () {
          if(mounted) {
              setState(() {
                  _showExplosion = false;
              });
          }
      });
      
      // Actualizar posición del libro
      _updateBookButtonPosition();
      
      // Desde el centro de la pantalla (donde está en detalle)
      final screenSize = MediaQuery.of(context).size;
      final currentCardX = screenSize.width / 2;
      final currentCardY = screenSize.height / 2;
      
      // Configurar animación de movimiento hacia el libro
      final bookCenter = Offset(
        _bookButtonPosition.dx + 25,
        _bookButtonPosition.dy + 25,
      );
      
      _cardPositionAnimation = Tween<Offset>(
        begin: Offset(currentCardX, currentCardY),
        end: bookCenter,
      ).animate(CurvedAnimation(
        parent: _cardToBookController,
        curve: Curves.easeInBack,
      ));
      
      _cardSizeAnimation = Tween<double>(
        begin: 1.0,
        end: 0.1,
      ).animate(CurvedAnimation(
        parent: _cardToBookController,
        curve: Curves.easeIn,
      ));
      
      // Iniciar animación
      await _cardToBookController.forward(from: 0);
      
      // Guardar en la colección (retorna false si ya existe)
      debugPrint('📦 Intentando guardar tarjeta: $objectName');
      final provider = context.read<ARCardProvider>();
      
      final wasNewCard = await provider.saveCollectibleCard(
        name: objectName,
        imagePath: objectImagePath,
      );
      
      // Guardar si fue nueva para mostrar mensaje correcto
      _lastCardWasNew = wasNewCard;
      
      debugPrint('✅ Tarjeta procesada correctamente (nueva: $wasNewCard)');
      
    } catch (e) {
      debugPrint('❌ Error durante guardado: $e');
      _lastCardWasNew = false;
    } finally {
      // SIEMPRE resetear estado, incluso si hay error
      debugPrint('🔄 Reseteando estado (finally block)...');
      
      // Resetear controllers primero
      _cardAppearController.reset();
      _cardToBookController.reset();
      _detailZoomController.reset();
      _cardSelfSpinController.stop();
      
      // IMPORTANTE: Forzar el reset de TODAS las variables de estado
      _isCardVisible = false;
      _isCardCaptured = false;
      _isAnimatingToBook = false;
      _isShowingDetail = false;
      _isCapturing = false;
      _detectedObject = null;
      
      debugPrint('✅ Variables reseteadas');
      
      // Ahora forzar rebuild con setState
      if (mounted) {
        setState(() {});
        
        // Reiniciar rotación para próxima tarjeta
        _cardSelfSpinController.repeat();
        
        // Mostrar texto flotante según si era nueva o duplicada
        if (_lastCardWasNew) {
          _addFloatingText('¡Tarjeta guardada!', AppTheme.successGreen, isSaved: true);
        } else {
          _addFloatingText('Ya posees este conocimiento', Colors.orange);
        }
        
        debugPrint('✅ Botón de captura debería ser visible ahora');
      }
    }
  }
  Future<void> _playSound(String assetPath) async {
    try {
      if (!widget.sfxEnabled) return;
      await _audioPlayer.setAsset(assetPath);
      await _audioPlayer.play();
    } catch (e) {
      // Ignorar errores de audio si el archivo no existe
      debugPrint('Error playing sound: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Vista de cámara en pantalla completa (sin recuadro)
          _buildCameraPreview(),

          // Tarjeta AR flotante
          if (_isCardVisible && _detectedObject != null)
            _buildFloatingCard(),

          // Botón de volver a la vista anterior (esquina superior izquierda)
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            child: GestureDetector(
              onTap: () {
                // Si hay tarjeta visible, primero la descartamos
                if (_isCardVisible) {
                  setState(() {
                    _isCardVisible = false;
                    _isCardCaptured = false;
                    _detectedObject = null;
                  });
                  _cardAppearController.reset();
                }
                // Volver a la vista anterior (donde está el botón "Jugar")
                Navigator.of(context).pop();
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          // Botón de colección (libro) - esquina superior derecha
          Positioned(
            key: _bookButtonKey,
            top: MediaQuery.of(context).padding.top + 16,
            right: 16,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CardCollectionScreen(),
                  ),
                );
              },
              child: Image.asset(
                'Mascota/libro.png',
                width: 50,
                height: 50,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.collections_bookmark,
                    color: Colors.amber,
                    size: 40,
                  );
                },
              ),
            ),
          ),

          // Instrucciones en la parte superior (solo si no hay tarjeta)
          if (!_isCardVisible)
            Positioned(
              top: MediaQuery.of(context).padding.top + 80,
              left: 24,
              right: 24,
              child: Container(
                // Instrucciones
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Toca la pantalla para detectar un objeto',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

              ),
            ),

          // Textos flotantes estilo WoW
          ..._floatingTexts.map((text) => _buildFloatingTextWidget(text)),

          // Botón grande de captura/detección (SIEMPRE visible excepto durante animación)
          // Usando AnimatedOpacity para mejor transición
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 40,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              opacity: _isAnimatingToBook ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: IgnorePointer(
                ignoring: _isAnimatingToBook,
                child: Center(
                  child: _buildCaptureButton(small: _isCardVisible && !_isShowingDetail),
                ),
              ),
            ),
          ),
          
          // Explosion Effect Layer
          if (_showExplosion)
             const Positioned.fill(
                 child: IgnorePointer(
                    child: ParticleSystem(
                        type: ParticleType.explosion,
                        numberOfParticles: 50,
                        color: Colors.amber,
                    ),
                 ),
             ),
        ],
      ),
    );
  }
  
  /// Widget de texto flotante estilo WoW
  Widget _buildFloatingTextWidget(FloatingText floatingText) {
    final maxAge = floatingText.isSaved ? 3.0 : 2.5;
    final opacity = (1.0 - (floatingText.age / maxAge)).clamp(0.0, 1.0);
    final yOffset = floatingText.age * (floatingText.isSaved ? 20 : 30);
    
    // Escala animada para efecto de aparición
    final scale = floatingText.isSaved 
        ? (1.0 + math.sin(floatingText.age * 3) * 0.1)
        : 1.0;
    
    return Positioned(
      left: 0,
      right: 0,
      top: floatingText.position.dy - yOffset,
      child: AnimatedOpacity(
        opacity: opacity,
        duration: const Duration(milliseconds: 100),
        child: Center(
          child: Transform.scale(
            scale: scale,
            child: Container(
              padding: floatingText.isSaved 
                  ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                  : EdgeInsets.zero,
              decoration: floatingText.isSaved 
                  ? BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: floatingText.color.withValues(alpha: 0.7),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: floatingText.color.withValues(alpha: 0.4),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    )
                  : null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (floatingText.isSaved) ...[
                    Icon(
                      Icons.check_circle,
                      color: floatingText.color,
                      size: 24,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      floatingText.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: floatingText.isSaved ? 20 : (floatingText.isDetection ? 24 : 20),
                        fontWeight: FontWeight.bold,
                        color: floatingText.color,
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 4,
                            offset: const Offset(2, 2),
                          ),
                          Shadow(
                            color: floatingText.color.withValues(alpha: 0.5),
                            blurRadius: 10,
                            offset: Offset.zero,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Tarjeta flotante AR - Posicionada en coordenadas del "mundo real"
  /// Se queda fija en el espacio - si mueves el teléfono, la tarjeta "se va"
  Widget _buildFloatingCard() {
    if (_isAnimatingToBook) {
      // Animación hacia el libro
      return AnimatedBuilder(
        animation: _cardToBookController,
        builder: (context, child) {
          return Positioned(
            left: _cardPositionAnimation.value.dx - 100 * _cardSizeAnimation.value,
            top: _cardPositionAnimation.value.dy - 140 * _cardSizeAnimation.value,
            child: Stack(
                alignment: Alignment.center,
                children: [
                    // Sparkles during animation
                     SizedBox(
                         width: 200 * _cardSizeAnimation.value,
                         height: 280 * _cardSizeAnimation.value,
                         child: ParticleSystem(
                             type: ParticleType.sparkles,
                             numberOfParticles: 20,
                             color: Colors.yellow.withOpacity(0.5),
                         ),
                     ),
                     // Actual Card Widget
                     Transform.scale(
                       scale: _cardSizeAnimation.value,
                       child: _buildCardWidget(),
                     ),
                ]
            ),
          );
        },
      );
    }
    
    // Calcular desplazamiento basado en la diferencia de rotación del teléfono
    // Si el usuario mueve el teléfono, la tarjeta se "queda atrás" en el mundo
    final deltaRotationX = _phoneRotationX - _cardAnchorRotationX;
    final deltaRotationY = _phoneRotationY - _cardAnchorRotationY;
    
    // Convertir rotación a desplazamiento en pantalla (sensibilidad alta para efecto AR)
    final screenSize = MediaQuery.of(context).size;
    final offsetX = -deltaRotationX * screenSize.width * 0.8;
    final offsetY = -deltaRotationY * screenSize.height * 0.5;
    
    // Calcular posición final de la tarjeta
    final cardX = _arCardWorldPosition.dx + offsetX;
    final cardY = _arCardWorldPosition.dy + offsetY;
    
    // Verificar si la tarjeta está visible en pantalla
    final cardWidth = 180 * _arCardScale;
    final cardHeight = 250 * _arCardScale;
    final isOnScreen = cardX > -cardWidth && 
                       cardX < screenSize.width + cardWidth &&
                       cardY > -cardHeight && 
                       cardY < screenSize.height + cardHeight;
    
    if (!isOnScreen && !_isShowingDetail) {
      // Mostrar indicador de dirección cuando la tarjeta está fuera de pantalla
      return _buildOffScreenIndicator(cardX, cardY, screenSize);
    }
    
    // Si está mostrando detalle, centrar en pantalla
    if (_isShowingDetail) {
      return _buildDetailCard(screenSize, cardWidth, cardHeight);
    }
    
    // Tarjeta AR anclada a posición del "mundo real"
    return AnimatedBuilder(
      animation: Listenable.merge([
        _cardAppearController, 
        _cardBounceController,
        _cardSelfSpinController,
      ]),
      builder: (context, child) {
        // Rotación 3D en el eje Y para voltear la tarjeta (0 a π radianes = 180°)
        final flipRotationY = _cardSelfSpinAnimation.value;
        
        return Positioned(
          left: cardX - cardWidth / 2,
          top: cardY - cardHeight / 2 + _cardBounceAnimation.value,
          child: Transform.scale(
            scale: _cardScaleAnimation.value,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(flipRotationY),
              child: GestureDetector(
                onTap: _showCardDetail,
                child: SizedBox(
                  width: cardWidth,
                  height: cardHeight,
                  child: _buildFlippableCard(flipRotationY),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  /// Tarjeta en modo detalle (centrada, sin rotación, con información)
  Widget _buildDetailCard(Size screenSize, double cardWidth, double cardHeight) {
    return AnimatedBuilder(
      animation: _detailZoomController,
      builder: (context, child) {
        final zoomScale = _detailZoomAnimation.value;
        
        return Stack(
          children: [
            // Tarjeta centrada
            Positioned.fill(
              child: Center(
                child: GestureDetector(
                  onTap: _saveCard,
                  child: Transform.scale(
                    scale: zoomScale,
                    child: SizedBox(
                      width: cardWidth,
                      height: cardHeight,
                      child: _buildCardWidget(),
                    ),
                  ),
                ),
              ),
            ),
            // Texto pequeño centrado abajo
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 60,
              left: 0,
              right: 0,
              child: AnimatedOpacity(
                opacity: _detailZoomController.value,
                duration: const Duration(milliseconds: 300),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.touch_app, color: AppTheme.primaryYellow, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Toca para guardar',
                      style: TextStyle(
                        color: AppTheme.primaryYellow,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  
  /// Indicador cuando la tarjeta está fuera de pantalla
  Widget _buildOffScreenIndicator(double cardX, double cardY, Size screenSize) {
    // Calcular dirección hacia la tarjeta
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height / 2;
    final angle = math.atan2(cardY - centerY, cardX - centerX);
    
    // Posición del indicador en el borde de la pantalla
    final indicatorDistance = 80.0;
    final indicatorX = centerX + math.cos(angle) * (screenSize.width / 2 - indicatorDistance);
    final indicatorY = centerY + math.sin(angle) * (screenSize.height / 2 - indicatorDistance);
    
    return Positioned(
      left: indicatorX - 30,
      top: indicatorY - 30,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppTheme.primaryYellow.withOpacity(0.8),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryYellow.withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 3,
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_forward,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),
    );
  }

  /// Widget de la tarjeta - SOLO PNG transparente, sin fondo, sin indicadores
  Widget _buildCardWidget() {
    // Solo la imagen PNG del objeto (transparente, sin nada más)
    return Image.asset(
      _detectedObject!.cardImagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const Center(
          child: Icon(Icons.catching_pokemon, size: 80, color: Colors.amber),
        );
      },
    );
  }

  /// Widget de tarjeta volteada en 3D - Muestra frente o atrás según rotación
  Widget _buildFlippableCard(double rotationY) {
    // Determinar qué cara es visible basado en la rotación
    // Cuando la rotación está entre -π/2 y π/2, se ve el frente
    // Fuera de ese rango, se ve la parte de atrás (misma imagen volteada)
    final normalizedRotation = rotationY % (2 * math.pi);
    final showBack = normalizedRotation > math.pi / 2 && normalizedRotation < 3 * math.pi / 2;
    
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // Perspectiva 3D
        ..rotateY(rotationY),   // Rotación continua de toda la tarjeta
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Parte trasera (misma imagen, sin voltear para que sea legible)
          // Se hace visible cuando showBack es true
          Opacity(
            opacity: showBack ? 1.0 : 0.0,
            child: _buildCardWidget(),
          ),
          // Parte frontal (siempre presente)
          // Se hace visible cuando showBack es false
          Opacity(
            opacity: showBack ? 0.0 : 1.0,
            child: _buildCardWidget(),
          ),
        ],
      ),
    );
  }

  /// Botón de captura con animación de pulso
  /// [small] si es true, muestra un botón más pequeño cuando hay tarjeta visible
  Widget _buildCaptureButton({bool small = false}) {
    final size = small ? 70.0 : 120.0;
    final iconSize = small ? 28.0 : 40.0;
    final fontSize = small ? 9.0 : 12.0;
    
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = 1.0 + (_pulseController.value * 0.05);
        return GestureDetector(
          onTap: _detectAndCapture,
          child: Transform.scale(
            scale: _isCapturing ? 0.9 : scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryYellow,
                    AppTheme.primaryYellow.withOpacity(0.7),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryYellow.withOpacity(0.5),
                    blurRadius: 20 + (_pulseController.value * 10),
                    spreadRadius: small ? 2 : 5,
                  ),
                ],
                border: Border.all(
                  color: Colors.white,
                  width: small ? 2 : 4,
                ),
              ),
              child: _isCapturing
                  ? Center(
                      child: SizedBox(
                        width: iconSize,
                        height: iconSize,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: iconSize,
                        ),
                        if (!small) ...[
                          const SizedBox(height: 4),
                          Text(
                            'CAPTURAR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: fontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  /// Vista previa de la cámara
  Widget _buildCameraPreview() {
    if (!_isCameraInitialized || _cameraController == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.amber),
              SizedBox(height: 16),
              Text(
                'Iniciando cámara...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _cameraController!.value.previewSize?.height ?? 0,
          height: _cameraController!.value.previewSize?.width ?? 0,
          child: CameraPreview(_cameraController!),
        ),
      ),
    );
  }
}
