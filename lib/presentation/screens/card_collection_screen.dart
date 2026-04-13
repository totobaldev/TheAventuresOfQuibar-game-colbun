import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'dart:math' as math;
import '../../core/theme/app_theme.dart';
import '../../data/models/collectible_card.dart';
import 'dart:ui'; // For Glassmorphism
import '../../data/models/museum_object.dart';
import '../widgets/particle_system.dart';

class CardCollectionScreen extends StatefulWidget {
  const CardCollectionScreen({super.key});

  @override
  State<CardCollectionScreen> createState() => _CardCollectionScreenState();
}

class _CardCollectionScreenState extends State<CardCollectionScreen> with TickerProviderStateMixin {
  MuseumObject? _selectedCard;
  late AnimationController _zoomController;
  late AnimationController _rotationController;
  late Animation<double> _zoomAnimation;
  late Animation<double> _rotationAnimation;
  
  // Key para refrescar el FutureBuilder después de eliminar
  int _refreshKey = 0;

  @override
  void initState() {
    super.initState();
    _zoomController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    
    _zoomAnimation = CurvedAnimation(
      parent: _zoomController,
      curve: Curves.easeOutBack,
    );
    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(_rotationController);
  }

  @override
  void dispose() {
    _zoomController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _showCardDetail(MuseumObject card) {
    setState(() {
      _selectedCard = card;
    });
    _zoomController.forward(from: 0);
    _rotationController.repeat();
  }

  void _hideCardDetail() {
    _zoomController.reverse().then((_) {
      setState(() {
        _selectedCard = null;
      });
      _rotationController.stop();
      _rotationController.reset();
    });
  }

  /// Muestra el diálogo de confirmación para olvidar una tarjeta
  Future<void> _showForgetDialog(MuseumObject card) async {
    final shouldForget = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _buildForgetDialog(card),
    );
    
    if (shouldForget == true) {
      await _forgetCard(card);
    }
  }

  /// Elimina la tarjeta de la colección
  Future<void> _forgetCard(MuseumObject card) async {
    try {
      final box = await Hive.openBox<CollectibleCard>('cards');
      
      // Buscar y eliminar la tarjeta por nombre
      final cardKey = box.keys.firstWhere(
        (key) => box.get(key)?.name == card.name,
        orElse: () => null,
      );
      
      if (cardKey != null) {
        await box.delete(cardKey);
        debugPrint('🗑️ Tarjeta "${card.name}" olvidada');
        
        // Refrescar la UI
        setState(() {
          _refreshKey++;
        });
        
        // Mostrar snackbar de confirmación
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'El conocimiento de ${card.name} se ha desvanecido...',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF7C4DFF),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error al olvidar tarjeta: $e');
    }
  }

  /// Construye el diálogo elegante de confirmación
  Widget _buildForgetDialog(MuseumObject card) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.darkBlue,
              AppTheme.deepBlue,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C4DFF).withValues(alpha: 0.3),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icono místico
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF7C4DFF).withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Color(0xFF7C4DFF),
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            
            // Título
            const Text(
              '¿Liberar este recuerdo?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            
            // Nombre de la criatura
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primaryYellow.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryYellow.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                card.name,
                style: const TextStyle(
                  color: AppTheme.primaryYellow,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Descripción
            Text(
              'Este registro se borrará de tu grimorio.\nDeberás encontrar la criatura nuevamente para recuperarlo.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            // Botones
            Row(
              children: [
                // Botón Cancelar
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    child: const Text(
                      'Conservar',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Botón Olvidar
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C4DFF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Liberar',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.darkBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'Mascota/libro.png',
              width: 30,
              height: 30,
              errorBuilder: (_, __, ___) => const Icon(Icons.collections_bookmark, color: Colors.amber),
            ),
            const SizedBox(width: 10),
            const Text(
              'Mi Colección',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
            // Background Particles
            const Positioned.fill(
                child: ParticleSystem(
                    type: ParticleType.dust,
                    numberOfParticles: 40,
                    color: Colors.white,
                ),
            ),
          FutureBuilder<Box<CollectibleCard>>(
            key: ValueKey(_refreshKey),
            future: Hive.openBox<CollectibleCard>('cards'),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryYellow),
                );
              }
              final box = snapshot.data;
              final capturedCards = box?.values.toList() ?? [];
              
              // Obtener lista de nombres capturados (Set para evitar duplicados)
              final capturedNames = capturedCards.map((c) => c.name).toSet();
              
              // Todas las tarjetas disponibles del museo
              final allObjects = MuseumObject.availableObjects;
              
              return Column(
                children: [
                  // Contador de progreso (usa capturedNames.length para contar únicas)
                  _buildProgressHeader(capturedNames.length, allObjects.length),
                  // Grid con TODAS las tarjetas (bloqueadas y desbloqueadas)
                  Expanded(
                    child: _buildAllCardsGrid(allObjects, capturedNames),
                  ),
                ],
              );
            },
          ),
          // Overlay de tarjeta ampliada
          if (_selectedCard != null) _buildCardDetailOverlay(),
        ],
      ),
    );
  }

  /// Overlay con la tarjeta ampliada
  Widget _buildCardDetailOverlay() {
    return GestureDetector(
      onTap: _hideCardDetail,
      child: AnimatedBuilder(
        animation: _zoomAnimation,
        builder: (context, child) {
          return Container(
            color: Colors.black.withValues(alpha: 0.85 * _zoomAnimation.value),
            child: Center(
              child: Transform.scale(
                scale: _zoomAnimation.value,
                child: GestureDetector(
                  onTap: () {}, // Evitar que el tap en la tarjeta cierre el overlay
                  child: _buildDetailCard(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Tarjeta en detalle con rotación 3D
  Widget _buildDetailCard() {
    final screenSize = MediaQuery.of(context).size;
    final cardWidth = screenSize.width * 0.75;
    final cardHeight = cardWidth * 1.4;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tarjeta con efecto 3D
        AnimatedBuilder(
          animation: _rotationAnimation,
          builder: (context, child) {
            // Efecto de brillo que rota
            final glowAngle = _rotationAnimation.value;
            
            return Container(
              width: cardWidth,
              height: cardHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  // Sombra base
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                  // Brillo dorado rotativo
                  BoxShadow(
                    color: AppTheme.primaryYellow.withValues(alpha: 0.3),
                    blurRadius: 40,
                    spreadRadius: 10,
                    offset: Offset(
                      math.cos(glowAngle) * 20,
                      math.sin(glowAngle) * 20,
                    ),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Glassmorphism Base
                    BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        color: Colors.black.withOpacity(0.2),
                      ),
                    ),
                    // Imagen de la tarjeta
                    Hero(
                      tag: 'card_${_selectedCard!.name}',
                      child: Image.asset(
                        _selectedCard!.cardImagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppTheme.darkBlue,
                          child: const Icon(Icons.image, size: 80, color: Colors.white38),
                        ),
                      ),
                    ),
                    // Efecto de brillo holográfico
                    ShaderMask(
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.1),
                            Colors.transparent,
                          ],
                          stops: [
                            (math.sin(glowAngle) + 1) / 4,
                            (math.sin(glowAngle) + 1) / 2,
                            (math.sin(glowAngle) + 3) / 4,
                          ],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.srcOver,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.primaryYellow.withOpacity(0.5),
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        // Nombre de la criatura
        Text(
          _selectedCard!.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(color: Colors.black, blurRadius: 10),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Descripción
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            _selectedCard!.description,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        // Botón para cerrar
        TextButton.icon(
          onPressed: _hideCardDetail,
          icon: const Icon(Icons.close, color: Colors.white70),
          label: const Text(
            'Toca para cerrar',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      ],
    );
  }

  /// Encabezado con progreso de colección
  Widget _buildProgressHeader(int captured, int total) {
    final progress = total > 0 ? captured / total : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.catching_pokemon, color: AppTheme.primaryYellow, size: 20),
              const SizedBox(width: 8),
              Text(
                '$captured / $total Criaturas',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.darkBlue,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryYellow),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  /// Grid con TODAS las tarjetas (bloqueadas y desbloqueadas)
  Widget _buildAllCardsGrid(List<MuseumObject> allObjects, Set<String> capturedNames) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: allObjects.length,
      itemBuilder: (context, index) {
        final obj = allObjects[index];
        final isUnlocked = capturedNames.contains(obj.name);
        return _buildCardSlot(obj, isUnlocked);
      },
    );
  }

  /// Widget de slot de tarjeta (bloqueada o desbloqueada)
  Widget _buildCardSlot(MuseumObject obj, bool isUnlocked) {
    return GestureDetector(
      onTap: isUnlocked ? () => _showCardDetail(obj) : null,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.darkBlue,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnlocked 
                ? AppTheme.primaryYellow.withValues(alpha: 0.5) 
                : Colors.grey.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Imagen de la tarjeta
              Padding(
                padding: const EdgeInsets.all(8),
                child: isUnlocked
                    ? Hero(
                        tag: 'card_${obj.name}',
                        child: Image.asset(
                          obj.cardImagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.image, size: 50, color: Colors.white38),
                          ),
                        ),
                      )
                    : ColorFiltered(
                        colorFilter: const ColorFilter.matrix(<double>[
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0, 0, 0, 1, 0,
                        ]),
                        child: Image.asset(
                          obj.cardImagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.image, size: 50, color: Colors.white38),
                          ),
                        ),
                      ),
              ),
              
              // Overlay de bloqueo con candado
              if (!isUnlocked)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock,
                        color: Colors.white70,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              
              // Nombre en la parte inferior
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                  child: Text(
                    isUnlocked ? obj.name : '???',
                    style: TextStyle(
                      color: isUnlocked ? Colors.white : Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              
              // Indicador de desbloqueado
              if (isUnlocked)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.successGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              
              // Botón de olvidar (basurero) - solo para tarjetas desbloqueadas
              if (isUnlocked)
                Positioned(
                  top: 8,
                  left: 8,
                  child: GestureDetector(
                    onTap: () => _showForgetDialog(obj),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.red.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 16,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
