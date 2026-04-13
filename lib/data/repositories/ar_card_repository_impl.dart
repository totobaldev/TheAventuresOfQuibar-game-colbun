import '../../domain/entities/ar_card.dart';
import '../../domain/repositories/ar_card_repository.dart';
import '../datasources/ar_card_local_datasource.dart';
import '../models/ar_card_model.dart';

/// Implementación del repositorio de tarjetas AR
class ARCardRepositoryImpl implements ARCardRepository {
  final ARCardLocalDataSource localDataSource;

  ARCardRepositoryImpl({required this.localDataSource});

  @override
  Future<List<ARCard>> getCapturedCards() async {
    final models = await localDataSource.getCapturedCards();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<ARCard>> getAvailableCards() async {
    final models = await localDataSource.getAvailableCards();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> captureCard(ARCard card) async {
    await localDataSource.captureCard(card.id);
  }

  @override
  Future<void> saveCard(ARCard card) async {
    final model = ARCardModel.fromEntity(card);
    await localDataSource.saveCard(model);
  }

  @override
  Future<void> deleteCard(String cardId) async {
    await localDataSource.deleteCard(cardId);
  }

  @override
  Future<ARCard?> getCardById(String cardId) async {
    final model = localDataSource.getCardById(cardId);
    return model?.toEntity();
  }

  @override
  Future<void> updateCardRotation(String cardId, double rotation) async {
    await localDataSource.updateCardRotation(cardId, rotation);
  }
}
