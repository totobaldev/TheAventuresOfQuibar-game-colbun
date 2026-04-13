import 'package:hive/hive.dart';
import '../../domain/entities/ar_card.dart';

part 'ar_card_model.g.dart';

/// Modelo de datos para ARCard con soporte Hive
@HiveType(typeId: 0)
class ARCardModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  String imagePath;

  @HiveField(4)
  DateTime capturedAt;

  @HiveField(5)
  String category;

  @HiveField(6)
  bool isCaptured;

  @HiveField(7)
  double rotation;

  ARCardModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.capturedAt,
    required this.category,
    this.isCaptured = false,
    this.rotation = 0.0,
  });

  /// Convierte el modelo a entidad de dominio
  ARCard toEntity() {
    return ARCard(
      id: id,
      name: name,
      description: description,
      imagePath: imagePath,
      capturedAt: capturedAt,
      category: category,
      isCaptured: isCaptured,
      rotation: rotation,
    );
  }

  /// Crea un modelo desde una entidad de dominio
  factory ARCardModel.fromEntity(ARCard entity) {
    return ARCardModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      imagePath: entity.imagePath,
      capturedAt: entity.capturedAt,
      category: entity.category,
      isCaptured: entity.isCaptured,
      rotation: entity.rotation,
    );
  }

  /// Crea un modelo desde JSON
  factory ARCardModel.fromJson(Map<String, dynamic> json) {
    return ARCardModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      imagePath: json['imagePath'],
      capturedAt: DateTime.parse(json['capturedAt']),
      category: json['category'],
      isCaptured: json['isCaptured'] ?? false,
      rotation: json['rotation'] ?? 0.0,
    );
  }

  /// Convierte el modelo a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imagePath': imagePath,
      'capturedAt': capturedAt.toIso8601String(),
      'category': category,
      'isCaptured': isCaptured,
      'rotation': rotation,
    };
  }
}
