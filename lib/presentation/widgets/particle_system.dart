import 'dart:math';
import 'package:flutter/material.dart';

enum ParticleType {
  dust, // Ambiente, lento, flota
  sparkles, // Brillo, rápido, alrededor de un objeto
  explosion, // Expansión rápida desde el centro
}

class ParticleSystem extends StatefulWidget {
  final ParticleType type;
  final int numberOfParticles;
  final Color color;
  final Widget? child;
  final bool active; // Si está generando nuevas partículas

  const ParticleSystem({
    super.key,
    this.type = ParticleType.dust,
    this.numberOfParticles = 50,
    this.color = Colors.white,
    this.child,
    this.active = true,
  });

  @override
  State<ParticleSystem> createState() => _ParticleSystemState();
}

class _ParticleSystemState extends State<ParticleSystem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final Random _random = Random();
  Size _widgetSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _controller.addListener(_updateParticles);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Inicializar algunas partículas si es ambiente
    if (_particles.isEmpty && widget.type == ParticleType.dust) {
        for (int i = 0; i < widget.numberOfParticles; i++) {
            _particles.add(_createParticle(ensureVisible: true));
        }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  void _updateParticles() {
      if (!mounted) return;
      
      // Update existing particles
      for (var particle in _particles) {
          particle.update();
      }
      
      // Remove dead particles
      _particles.removeWhere((p) => p.isDead);
      
      // Spawn new particles if active
      if (widget.active && _particles.length < widget.numberOfParticles) {
          int spawnCount = 1;
          if (widget.type == ParticleType.explosion) spawnCount = 10;
          
          for(int i=0; i<spawnCount; i++){
               if (_particles.length < widget.numberOfParticles) {
                   _particles.add(_createParticle());
               }
          }
      }
      
      setState(() {});
  }
  
  _Particle _createParticle({bool ensureVisible = false}) {
      final size = _widgetSize.isEmpty ? MediaQuery.of(context).size : _widgetSize;
      double x, y, dx, dy, life, sizeP;
      
      switch (widget.type) {
          case ParticleType.dust:
             x = _random.nextDouble() * size.width;
             y = ensureVisible ? _random.nextDouble() * size.height : size.height + 10;
             dx = (_random.nextDouble() - 0.5) * 0.5;
             dy = -_random.nextDouble() * 1.5 - 0.5; // Flota hacia arriba
             life = 5.0 + _random.nextDouble() * 5.0;
             sizeP = 2.0 + _random.nextDouble() * 3.0;
             break;
          case ParticleType.sparkles:
             // Centro o alrededor de algo (asumiendo fullscreen por ahora, idealmente pasamos offset)
             double centerX = size.width / 2;
             double centerY = size.height / 2;
             double angle = _random.nextDouble() * 2 * pi;
             double radius = 50 + _random.nextDouble() * 100;
             x = centerX + cos(angle) * radius;
             y = centerY + sin(angle) * radius;
             dx = (_random.nextDouble() - 0.5) * 2;
             dy = (_random.nextDouble() - 0.5) * 2;
             life = 0.5 + _random.nextDouble() * 1.0;
             sizeP = 2.0 + _random.nextDouble() * 4.0;
             break;
          case ParticleType.explosion:
             double centerX = size.width / 2;
             double centerY = size.height / 2;
             x = centerX;
             y = centerY;
             double angle = _random.nextDouble() * 2 * pi;
             double speed = 2.0 + _random.nextDouble() * 8.0;
             dx = cos(angle) * speed;
             dy = sin(angle) * speed;
             life = 1.0 + _random.nextDouble() * 0.5;
             sizeP = 4.0 + _random.nextDouble() * 6.0;
             break;
      }
      
      return _Particle(
          x: x, 
          y: y, 
          dx: dx, 
          dy: dy, 
          life: life, 
          maxLife: life, 
          size: sizeP, 
          color: widget.color
      );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _widgetSize = constraints.biggest;
        return Stack(
          children: [
            if (widget.child != null) widget.child!,
            IgnorePointer(
              child: CustomPaint(
                size: Size.infinite,
                painter: _ParticlePainter(_particles),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Particle {
  double x;
  double y;
  double dx;
  double dy;
  double life;
  double maxLife;
  double size;
  Color color;

  _Particle({
    required this.x,
    required this.y,
    required this.dx,
    required this.dy,
    required this.life,
    required this.maxLife,
    required this.size,
    required this.color,
  });
  
  bool get isDead => life <= 0;
  
  void update() {
    x += dx;
    y += dy;
    life -= 0.016; // Aprox 60fps
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;

  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final opacity = (particle.life / particle.maxLife).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..style = PaintingStyle.fill; // Fixed: withValues -> withOpacity as withValues is for ColorScheme

      canvas.drawCircle(Offset(particle.x, particle.y), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
