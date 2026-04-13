import 'package:hive/hive.dart';
import '../models/ar_card_model.dart';
import '../../core/constants/app_constants.dart';

/// Data source local usando Hive para gestionar tarjetas AR
class ARCardLocalDataSource {
  late Box<ARCardModel> _cardBox;

  /// Inicializa el data source
  Future<void> init() async {
    _cardBox = await Hive.openBox<ARCardModel>(AppConstants.cardBoxName);
    
    // Si no hay tarjetas, inicializar con tarjetas de ejemplo
    if (_cardBox.isEmpty) {
      await _initializeDefaultCards();
    }
  }

  /// Inicializa tarjetas por defecto
  Future<void> _initializeDefaultCards() async {
    final defaultCards = [
      ARCardModel(
        id: '1',
        name: 'Piedra del Sol',
        description: 'Antigua piedra sagrada de los pueblos originarios',
        imagePath: 'assets/cards/card_placeholder.png',
        capturedAt: DateTime.now(),
        category: AppConstants.categoryAncient,
        isCaptured: false,
      ),
      ARCardModel(
        id: '2',
        name: 'Cóndor Místico',
        description: 'Ave sagrada de los Andes',
        imagePath: 'assets/cards/card_placeholder.png',
        capturedAt: DateTime.now(),
        category: AppConstants.categoryMythical,
        isCaptured: false,
      ),
      ARCardModel(
        id: '3',
        name: 'Árbol Ancestral',
        description: 'Guardián del bosque milenario',
        imagePath: 'assets/cards/card_placeholder.png',
        capturedAt: DateTime.now(),
        category: AppConstants.categoryNature,
        isCaptured: false,
      ),
    ];

    for (var card in defaultCards) {
      await _cardBox.put(card.id, card);
    }
  }

  /// Obtiene todas las tarjetas
  Future<List<ARCardModel>> getAllCards() async {
    return _cardBox.values.toList();
  }

  /// Obtiene tarjetas capturadas
  Future<List<ARCardModel>> getCapturedCards() async {
    return _cardBox.values.where((card) => card.isCaptured).toList();
  }

  /// Obtiene tarjetas disponibles (no capturadas)
  Future<List<ARCardModel>> getAvailableCards() async {
    return _cardBox.values.where((card) => !card.isCaptured).toList();
  }

  /// Guarda una tarjeta
  Future<void> saveCard(ARCardModel card) async {
    await _cardBox.put(card.id, card);
  }

  /// Actualiza una tarjeta
  Future<void> updateCard(ARCardModel card) async {
    await _cardBox.put(card.id, card);
  }

  /// Elimina una tarjeta
  Future<void> deleteCard(String cardId) async {
    await _cardBox.delete(cardId);
  }

  /// Obtiene una tarjeta por ID
  ARCardModel? getCardById(String cardId) {
    return _cardBox.get(cardId);
  }

  /// Marca una tarjeta como capturada
  Future<void> captureCard(String cardId) async {
    final card = _cardBox.get(cardId);
    if (card != null) {
      card.isCaptured = true;
      card.capturedAt = DateTime.now();
      await card.save();
    }
  }

  /// Actualiza la rotación de una tarjeta
  Future<void> updateCardRotation(String cardId, double rotation) async {
    final card = _cardBox.get(cardId);
    if (card != null) {
      card.rotation = rotation;
      await card.save();
    }
  }

  /// Cierra el box
  Future<void> close() async {
    await _cardBox.close();
  }
}
