import 'package:hive/hive.dart';

part 'collectible_card.g.dart';

@HiveType(typeId: 1)
class CollectibleCard extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String imagePath;

  @HiveField(3)
  final DateTime capturedAt;

  CollectibleCard({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.capturedAt,
  });
}
