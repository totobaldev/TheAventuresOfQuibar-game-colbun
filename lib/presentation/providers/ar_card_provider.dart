import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vibration/vibration.dart';
import '../../domain/entities/ar_card.dart';
import '../../domain/usecases/get_captured_cards.dart';
import '../../domain/usecases/get_available_cards.dart';
import '../../domain/usecases/capture_card.dart';
import '../../domain/usecases/update_card_rotation.dart';
import '../../core/constants/app_constants.dart';
import 'package:hive/hive.dart';
import '../../data/models/collectible_card.dart';

/// Provider para gestionar el estado de las tarjetas AR
class ARCardProvider with ChangeNotifier {
    /// Verifica si una tarjeta ya fue capturada (por nombre)
    Future<bool> isCardAlreadyCaptured(String name) async {
      try {
        final box = await Hive.openBox<CollectibleCard>('cards');
        final exists = box.values.any((card) => card.name == name);
        return exists;
      } catch (e) {
        debugPrint('❌ Error verificando tarjeta: $e');
        return false;
      }
    }

    /// Elimina una tarjeta de la colección (para poder recapturarla)
    Future<bool> deleteCollectibleCard(String name) async {
      try {
        final box = await Hive.openBox<CollectibleCard>('cards');
        
        // Buscar la tarjeta por nombre
        final cardKey = box.keys.firstWhere(
          (key) => box.get(key)?.name == name,
          orElse: () => null,
        );
        
        if (cardKey != null) {
          await box.delete(cardKey);
          debugPrint('🗑️ Tarjeta "$name" eliminada de la colección');
          notifyListeners();
          return true;
        }
        
        debugPrint('⚠️ Tarjeta "$name" no encontrada para eliminar');
        return false;
      } catch (e) {
        debugPrint('❌ Error al eliminar tarjeta: $e');
        return false;
      }
    }

    /// Guarda una nueva tarjeta coleccionable en Hive (solo si no existe)
    /// Retorna true si se guardó, false si ya existía
    Future<bool> saveCollectibleCard({
      required String name,
      required String imagePath,
    }) async {
      try {
        final box = await Hive.openBox<CollectibleCard>('cards');
        
        // Verificar si ya existe una tarjeta con este nombre
        final alreadyExists = box.values.any((card) => card.name == name);
        if (alreadyExists) {
          debugPrint('ℹ️ Tarjeta "$name" ya existe en la colección, ignorando...');
          return false;
        }
        
        debugPrint('💾 Guardando tarjeta: $name');
        final id = DateTime.now().millisecondsSinceEpoch.toString();
        final card = CollectibleCard(
          id: id,
          name: name,
          imagePath: imagePath,
          capturedAt: DateTime.now(),
        );
        await box.put(id, card);
        debugPrint('✅ Tarjeta guardada exitosamente: $name (ID: $id)');
        debugPrint('   Total tarjetas en caja: ${box.length}');
        notifyListeners();
        return true;
      } catch (e) {
        debugPrint('❌ Error al guardar tarjeta: $e');
        return false;
      }
    }
  final GetCapturedCards getCapturedCards;
  final GetAvailableCards getAvailableCards;
  final CaptureCard captureCard;
  final UpdateCardRotation updateCardRotation;

  List<ARCard> _capturedCards = [];
  List<ARCard> _availableCards = [];
  ARCard? _currentCard;
  bool _isLoading = false;
  bool _isCardDetected = false;
  double _cardRotation = 0.0;
  bool _showMysticalEffect = false;
  
  final AudioPlayer _audioPlayer = AudioPlayer();

  ARCardProvider({
    required this.getCapturedCards,
    required this.getAvailableCards,
    required this.captureCard,
    required this.updateCardRotation,
  });

  // Getters
  List<ARCard> get capturedCards => _capturedCards;
  List<ARCard> get availableCards => _availableCards;
  ARCard? get currentCard => _currentCard;
  bool get isLoading => _isLoading;
  bool get isCardDetected => _isCardDetected;
  double get cardRotation => _cardRotation;
  bool get showMysticalEffect => _showMysticalEffect;

  /// Inicializa el provider
  Future<void> initialize() async {
    await loadCards();
  }

  /// Carga todas las tarjetas
  Future<void> loadCards() async {
    _isLoading = true;
    notifyListeners();

    try {
      _capturedCards = await getCapturedCards();
      _availableCards = await getAvailableCards();
    } catch (e) {
      debugPrint('Error loading cards: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Simula la detección de una tarjeta (HU01)
  void simulateCardDetection() {
    if (_availableCards.isNotEmpty) {
      _currentCard = _availableCards.first;
      _isCardDetected = true;
      _cardRotation = 0.0;
      notifyListeners();
    }
  }

  /// Oculta la tarjeta actual
  void hideCurrentCard() {
    _isCardDetected = false;
    _currentCard = null;
    _cardRotation = 0.0;
    _showMysticalEffect = false;
    notifyListeners();
  }

  /// Rota la tarjeta 360° con efecto místico (HU02)
  Future<void> rotateCard() async {
    if (_currentCard == null) return;

    _showMysticalEffect = true;
    notifyListeners();

    // Animación de rotación
    for (int i = 0; i <= 360; i += 10) {
      _cardRotation = i.toDouble();
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 20));
    }

    // Vibración
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: AppConstants.vibrationDuration.inMilliseconds);
    }

    // Actualizar rotación en la base de datos
    await updateCardRotation(_currentCard!.id, _cardRotation);

    _showMysticalEffect = false;
    notifyListeners();
  }

  /// Captura la tarjeta actual (HU03)
  Future<void> captureCurrentCard() async {
    if (_currentCard == null) return;

    try {
      // Reproducir sonido de captura
      await _playSound(AppConstants.captureSound);

      // Vibración de captura
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: AppConstants.vibrationDuration.inMilliseconds);
      }

      // Efecto místico
      _showMysticalEffect = true;
      notifyListeners();

      await Future.delayed(AppConstants.captureAnimationDuration);

      // Capturar la tarjeta
      await captureCard(_currentCard!);

      // Recargar tarjetas
      await loadCards();

      _showMysticalEffect = false;
      _isCardDetected = false;
      _currentCard = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error capturing card: $e');
      _showMysticalEffect = false;
      notifyListeners();
    }
  }

  /// Reproduce un sonido
  Future<void> _playSound(String assetPath) async {
    try {
      await _audioPlayer.setAsset(assetPath);
      await _audioPlayer.play();
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
