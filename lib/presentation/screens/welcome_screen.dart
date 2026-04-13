import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:just_audio/just_audio.dart';
import 'ar_camera_screen.dart';
import 'card_collection_screen.dart';
import '../widgets/particle_system.dart';
import '../../core/theme/app_theme.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
    @override
    void initState() {
      super.initState();
      print('[WelcomeScreen] initState llamado');
      WidgetsBinding.instance.addObserver(this);
      _audioPlayer = AudioPlayer();
      _playLoopMusic();
    }
  double _musicVolume = 1.0;
  bool _musicEnabled = true;
  bool _sfxEnabled = true;

  late AudioPlayer _audioPlayer;

  late final AnimationController _playController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  late final AnimationController _configController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  late final AnimationController _libroController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playController.dispose();
    _configController.dispose();
    _libroController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _playLoopMusic();
    } else if (state == AppLifecycleState.paused) {
      _audioPlayer.stop();
    }
  }
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _audioPlayer = AudioPlayer();
    _playLoopMusic();
  }

  Future<void> _playLoopMusic() async {
    try {
      await _audioPlayer.setAsset('Mascota/1125.WAV');
      await _audioPlayer.setLoopMode(LoopMode.one);
      await _audioPlayer.play();
    } catch (e) {
      // Ignorar errores de audio
    }
  }

  void _updateMusicVolume() {
    if (_musicEnabled) {
      _audioPlayer.setVolume(_musicVolume);
    } else {
      _audioPlayer.setVolume(0);
    }
  }

  Future<void> _startGame(BuildContext context) async {
    // Solicitar permisos de cámara antes de navegar
    final status = await Permission.camera.request();
    if (status.isGranted) {
      await _audioPlayer.stop();
      await Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => ARCameraScreen(sfxEnabled: _sfxEnabled),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
      // Cuando vuelve, reiniciar la música
      if (mounted) {
        _playLoopMusic();
      }
    } else if (status.isPermanentlyDenied) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Acceso a Cámara Necesario'),
          content: const Text('Para descubrir los misterios de Quíbar, necesitamos acceso a tu cámara. Por favor, habilítalo en la configuración.'),
          actions: [
            TextButton(
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
              child: const Text('Abrir Configuración'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Permiso Requerido'),
          content: const Text('La experiencia AR requiere uso de la cámara. Por favor concede el permiso para continuar.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print('[WelcomeScreen] build llamado');
    return Scaffold(
      body: Stack(
        children: [
          // Fondo principal
          Positioned.fill(
            child: Container(
               color: AppTheme.backgroundColor, // Fallback background
               child: Image.asset(
                'Mascota/home.png',
                fit: BoxFit.cover,
               ),
            ),
          ),
          // Partículas de ambiente (Polvo mágico)
          Positioned.fill(
            child: ParticleSystem(
              type: ParticleType.dust,
              numberOfParticles: 30,
              color: AppTheme.primaryYellow.withOpacity(0.6), // Adapt to light theme
            ),
          ),
          // Botones y contenido
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  // Fila superior: libro (izquierda) y config (derecha)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Botón de colección de tarjetas con animación
                      AnimatedBuilder(
                        animation: _libroController,
                        builder: (context, child) {
                          print('[WelcomeScreen] AnimatedBuilder (libro) build');
                          return Transform.scale(
                            scale: 1 + 0.10 * _libroController.value,
                            child: ParticleSystem(
                              type: ParticleType.sparkles,
                              numberOfParticles: 15,
                              color: AppTheme.primaryYellow,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 400),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9), // Light theme friendly
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryYellow.withOpacity(0.6),
                                      blurRadius: 15,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Image.asset('Mascota/libro.png', width: 56, height: 56),
                                  onPressed: () async {
                                    print('[WelcomeScreen] Botón libro presionado');
                                    await _audioPlayer.stop();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => const CardCollectionScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      // Botón de configuración arriba a la derecha con animación
                      AnimatedBuilder(
                        animation: _configController,
                        builder: (context, child) {
                          print('[WelcomeScreen] AnimatedBuilder (config) build');
                          return Transform.scale(
                            scale: 1 + 0.08 * _configController.value,
                            child: ParticleSystem(
                              type: ParticleType.sparkles,
                              numberOfParticles: 10,
                              color: AppTheme.primaryYellow,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 400),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryYellow.withOpacity(0.4),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Image.asset('Mascota/config.png', width: 40, height: 40),
                                  onPressed: () => _showSettingsDialog(context),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  // Quíbar personaje centrado
                  const SizedBox(height: 32),
                  Center(
                    child: Image.asset('Mascota/consejo1.png', width: 120, height: 160),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedBuilder(
                        animation: _playController,
                        builder: (context, child) {
                          print('[WelcomeScreen] AnimatedBuilder (play) build');
                          return GestureDetector(
                            onTap: () => _startGame(context),
                            child: Transform.scale(
                              scale: 1 + 0.15 * _playController.value, // Increased scale effect
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 100), // Faster response
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.yellow.withOpacity(0.4), // Golden glow
                                      blurRadius: 20 + 10 * _playController.value,
                                      spreadRadius: 2 + 5 * _playController.value,
                                    ),
                                  ],
                                  shape: BoxShape.circle,
                                ),
                                child: Image.asset('Mascota/play.png', width: 160, height: 160),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        // Usamos StatefulBuilder para actualizar el slider dentro del diálogo
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text(
                'Configuración', 
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.darkBlue, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Sección Música ---
                  const Text('Música', style: TextStyle(color: AppTheme.darkBlue, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.music_note, color: AppTheme.primaryYellow),
                      const SizedBox(width: 12),
                      const Text('Música de fondo', style: TextStyle(color: AppTheme.textDark)),
                      const Spacer(),
                      Switch(
                        value: _musicEnabled,
                        activeThumbColor: AppTheme.primaryYellow,
                        onChanged: (val) {
                          setStateDialog(() {
                            _musicEnabled = val;
                          });
                          setState(() { // Actualizar estado del widget padre
                            _musicEnabled = val;
                            _updateMusicVolume();
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16), // Separador entre el switch y el slider
                  // Slider de Volumen (solo visible si la música está activada)
                  AnimatedOpacity(
                    opacity: _musicEnabled ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Row(
                      children: [
                        const Icon(Icons.volume_down, size: 20, color: AppTheme.textLight),
                        Expanded(
                          child: Slider(
                            value: _musicVolume,
                            min: 0.0,
                            max: 1.0,
                            activeColor: AppTheme.primaryYellow,
                            onChanged: (value) {
                              setStateDialog(() {
                                _musicVolume = value;
                              });
                              setState(() {
                                _musicVolume = value;
                                _updateMusicVolume();
                              });
                            },
                          ),
                        ),
                        const Icon(Icons.volume_up, size: 20, color: AppTheme.textLight),
                      ],
                    ),
                  ),
                  const Divider(height: 24, thickness: 1, color: AppTheme.textLight),
                  
                  // --- Sección Sonidos ---
                  const Text('Sonidos', style: TextStyle(color: AppTheme.darkBlue, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.volume_up_rounded, color: AppTheme.accentOrange),
                      const SizedBox(width: 12),
                      const Text('Efectos de sonido', style: TextStyle(color: AppTheme.textDark)),
                      const Spacer(),
                      Switch(
                        value: _sfxEnabled,
                        activeThumbColor: AppTheme.accentOrange,
                        onChanged: (val) {
                          setStateDialog(() {
                            _sfxEnabled = val;
                          });
                          setState(() {
                            _sfxEnabled = val;
                            // TODO: Implementar lógica global de SFX
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar', style: TextStyle(color: AppTheme.darkBlue)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}