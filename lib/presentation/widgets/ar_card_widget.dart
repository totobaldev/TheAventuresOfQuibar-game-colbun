import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../domain/entities/ar_card.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

/// Widget que muestra una tarjeta AR en 3D con efectos místicos
class ARCardWidget extends StatelessWidget {
  final ARCard card;
  final double rotation;
  final bool showMysticalEffect;
  final VoidCallback? onTap;

  const ARCardWidget({
    super.key,
    required this.card,
    this.rotation = 0.0,
    this.showMysticalEffect = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(rotation * math.pi / 180),
        child: Container(
          width: 280,
          height: 400,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
            boxShadow: [
              BoxShadow(
                color: showMysticalEffect
                    ? AppTheme.primaryYellow.withOpacity(0.6)
                    : Colors.black.withOpacity(0.3),
                blurRadius: showMysticalEffect ? 30 : 15,
                spreadRadius: showMysticalEffect ? 5 : 2,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Imagen de la tarjeta
              ClipRRectangle(
                borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                child: Image.asset(
                  card.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppTheme.cardColor,
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 80,
                        color: Colors.white30,
                      ),
                    );
                  },
                ),
              ),

              // Gradiente inferior
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(AppConstants.cardBorderRadius),
                      bottomRight: Radius.circular(AppConstants.cardBorderRadius),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.8),
                      ],
                    ),
                  ),
                ),
              ),

              // Información de la tarjeta
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.name,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      card.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Efecto místico (glow animado)
              if (showMysticalEffect)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                      border: Border.all(
                        color: AppTheme.primaryYellow,
                        width: 3,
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

class ClipRRectangle extends StatelessWidget {
  final BorderRadius borderRadius;
  final Widget child;

  const ClipRRectangle({
    super.key,
    required this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: child,
    );
  }
}
