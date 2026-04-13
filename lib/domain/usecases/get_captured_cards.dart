import '../entities/ar_card.dart';
import '../repositories/ar_card_repository.dart';

/// Caso de uso para obtener tarjetas capturadas
class GetCapturedCards {
  final ARCardRepository repository;

  GetCapturedCards(this.repository);

  Future<List<ARCard>> call() async {
    return await repository.getCapturedCards();
  }
}
