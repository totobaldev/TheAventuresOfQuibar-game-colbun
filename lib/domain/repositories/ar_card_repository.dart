import '../entities/ar_card.dart';

/// Contrato del repositorio de tarjetas AR
abstract class ARCardRepository {
  /// Obtiene las tarjetas capturadas
  Future<List<ARCard>> getCapturedCards();

  /// Obtiene las tarjetas disponibles (no capturadas)
  Future<List<ARCard>> getAvailableCards();

  /// Captura una tarjeta
  Future<void> captureCard(ARCard card);

  /// Guarda una tarjeta
  Future<void> saveCard(ARCard card);

  /// Elimina una tarjeta
  Future<void> deleteCard(String cardId);

  /// Obtiene una tarjeta por ID
  Future<ARCard?> getCardById(String cardId);

  /// Actualiza la rotación de una tarjeta
  Future<void> updateCardRotation(String cardId, double rotation);
}
