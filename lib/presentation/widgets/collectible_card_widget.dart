import 'package:flutter/material.dart';
import 'dart:io';

class CollectibleCardWidget extends StatelessWidget {
  final String imagePath;
  final String name;

  const CollectibleCardWidget({
    super.key,
    required this.imagePath,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2/3,
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          image: const DecorationImage(
            image: AssetImage('Mascota/card-format.png'),
            fit: BoxFit.cover,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Imagen PNG en el círculo central
            Align(
              alignment: Alignment(0, -0.1),
              child: Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: ClipOval(
                  child: Image.file(
                    File(imagePath),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            // Nombre de la tarjeta en la parte inferior
            Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  shadows: [
                    Shadow(
                      color: Colors.white,
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
