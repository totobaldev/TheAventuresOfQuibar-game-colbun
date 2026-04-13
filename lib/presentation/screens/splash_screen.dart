import 'package:flutter/material.dart';
import 'dart:async';
import 'package:video_player/video_player.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/theme/app_theme.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
    late AudioPlayer _audioPlayer;
  late VideoPlayerController _videoController;
  bool _showLoading = false;
  bool _videoReady = false;

  late DateTime _startTime;
  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _playLoopMusic();
    _startTime = DateTime.now();
    print('[SplashScreen] Inicializando video...');
    _videoController = VideoPlayerController.asset('Mascota/1123.mp4')
      ..initialize().then((_) {
        setState(() {
          _videoReady = true;
        });
        print('[SplashScreen] Video inicializado correctamente.');
        _videoController.play();
        _videoController.setLooping(false);
        _videoController.addListener(() {
          if (_videoController.value.position >= _videoController.value.duration && !_videoController.value.isPlaying && !_showLoading) {
            setState(() {
              _showLoading = true;
            });
            print('[SplashScreen] Video finalizado, mostrando loading/consejo.');
            // Garantizar mínimo 2.5 segundos desde que inicia splash
            final elapsed = DateTime.now().difference(_startTime).inMilliseconds;
            final minSplashMs = 2500;
            final waitMs = elapsed < minSplashMs ? minSplashMs - elapsed : 0;
            Future.delayed(Duration(milliseconds: waitMs), () {
              print('[SplashScreen] Navegando a WelcomeScreen.');
              _navigateToWelcome();
            });
          }
        });
      }).catchError((e) {
        print('[SplashScreen] Error al inicializar el video: $e');
        setState(() {
          _videoReady = false;
          _showLoading = true;
        });
        // Ir a loading/consejo tras 2.5s si el video falla
        Future.delayed(const Duration(milliseconds: 2500), () {
          print('[SplashScreen] Navegando a WelcomeScreen tras error de video.');
          _navigateToWelcome();
        });
      });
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

  void _navigateToWelcome() {
    _audioPlayer.stop();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Stack(
        children: [
          Center(
            child: !_showLoading
                ? (_videoReady
                    ? AspectRatio(
                        aspectRatio: _videoController.value.aspectRatio,
                        child: VideoPlayer(_videoController),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 24),
                          Text(
                            'Cargando video de presentación...',
                            style: TextStyle(color: Colors.white.withOpacity(0.8)),
                          ),
                        ],
                      ))
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('Mascota/load-img.png', width: 260),
                      const SizedBox(height: 32),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            minHeight: 10,
                            backgroundColor: AppTheme.cardColor,
                            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryYellow),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          // Consejos en la parte baja
          if (_showLoading)
            Positioned(
              left: 0,
              right: 0,
              bottom: 32,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('Mascota/consejo1.png', width: 54, height: 72),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Consejo: Si juegas con amigos, es más divertido.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.left,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
