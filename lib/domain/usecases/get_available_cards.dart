import '../entities/ar_card.dart';
import '../repositories/ar_card_repository.dart';

/// Caso de uso para obtener tarjetas disponibles (no capturadas)
class GetAvailableCards {
  final ARCardRepository repository;

  GetAvailableCards(this.repository);

  Future<List<ARCard>> call() async {
    return await repository.getAvailableCards();
  }
}
