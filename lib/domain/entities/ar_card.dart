import 'package:equatable/equatable.dart';

/// Entidad que representa una tarjeta AR capturada
class ARCard extends Equatable {
  final String id;
  final String name;
  final String description;
  final String imagePath;
  final DateTime capturedAt;
  final String category;
  final bool isCaptured;
  final double rotation;

  const ARCard({
    required this.id,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.capturedAt,
    required this.category,
    this.isCaptured = false,
    this.rotation = 0.0,
  });

  ARCard copyWith({
    String? id,
    String? name,
    String? description,
    String? imagePath,
    DateTime? capturedAt,
    String? category,
    bool? isCaptured,
    double? rotation,
  }) {
    return ARCard(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      capturedAt: capturedAt ?? this.capturedAt,
      category: category ?? this.category,
      isCaptured: isCaptured ?? this.isCaptured,
      rotation: rotation ?? this.rotation,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        imagePath,
        capturedAt,
        category,
        isCaptured,
        rotation,
      ];
}
