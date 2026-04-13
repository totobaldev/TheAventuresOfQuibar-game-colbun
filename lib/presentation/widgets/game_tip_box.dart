import 'package:flutter/material.dart';

class GameTipBox extends StatelessWidget {
  final String imageAsset;
  final String tipText;
  final bool imageLeft;

  const GameTipBox({
    super.key,
    required this.imageAsset,
    required this.tipText,
    this.imageLeft = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.75),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (imageLeft) ...[
            Image.asset(imageAsset, width: 80, height: 110),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Text(
              tipText,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black54,
                    blurRadius: 4,
                  ),
                ],
              ),
              textAlign: TextAlign.left,
            ),
          ),
          if (!imageLeft) ...[
            const SizedBox(width: 16),
            Image.asset(imageAsset, width: 80, height: 110),
          ],
        ],
      ),
    );
  }
}
