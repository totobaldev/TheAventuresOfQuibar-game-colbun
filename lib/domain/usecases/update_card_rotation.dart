import '../repositories/ar_card_repository.dart';

/// Caso de uso para actualizar la rotación de una tarjeta
class UpdateCardRotation {
  final ARCardRepository repository;

  UpdateCardRotation(this.repository);

  Future<void> call(String cardId, double rotation) async {
    await repository.updateCardRotation(cardId, rotation);
  }
}
