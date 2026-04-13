import '../entities/ar_card.dart';
import '../repositories/ar_card_repository.dart';

/// Caso de uso para capturar una tarjeta
class CaptureCard {
  final ARCardRepository repository;

  CaptureCard(this.repository);

  Future<void> call(ARCard card) async {
    await repository.captureCard(card);
  }
}
