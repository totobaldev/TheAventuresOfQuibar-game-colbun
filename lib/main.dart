import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

// Core
import 'core/theme/app_theme.dart';

// Data
import 'data/models/ar_card_model.dart';
import 'data/models/collectible_card.dart';
import 'data/datasources/ar_card_local_datasource.dart';
import 'data/repositories/ar_card_repository_impl.dart';

// Domain
import 'domain/repositories/ar_card_repository.dart';
import 'domain/usecases/get_captured_cards.dart';
import 'domain/usecases/get_available_cards.dart';
import 'domain/usecases/capture_card.dart';
import 'domain/usecases/update_card_rotation.dart';

// Presentation
import 'presentation/providers/ar_card_provider.dart';
import 'presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar orientación
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Inicializar Hive
  await _initHive();

  runApp(const QuibarApp());
}

/// Inicializa Hive y registra adaptadores
Future<void> _initHive() async {
  await Hive.initFlutter();

  // Registrar adaptadores
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ARCardModelAdapter());
  }
  
  // Registrar adaptador para CollectibleCard (tarjetas capturadas)
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(CollectibleCardAdapter());
  }

  // Inicializar data source
  final dataSource = ARCardLocalDataSource();
  await dataSource.init();
}

class QuibarApp extends StatelessWidget {
  const QuibarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Data Source
        Provider<ARCardLocalDataSource>(
          create: (_) => ARCardLocalDataSource(),
        ),

        // Repository
        ProxyProvider<ARCardLocalDataSource, ARCardRepository>(
          update: (_, dataSource, __) => ARCardRepositoryImpl(
            localDataSource: dataSource,
          ),
        ),

        // Use Cases
        ProxyProvider<ARCardRepository, GetCapturedCards>(
          update: (_, repository, __) => GetCapturedCards(repository),
        ),
        ProxyProvider<ARCardRepository, GetAvailableCards>(
          update: (_, repository, __) => GetAvailableCards(repository),
        ),
        ProxyProvider<ARCardRepository, CaptureCard>(
          update: (_, repository, __) => CaptureCard(repository),
        ),
        ProxyProvider<ARCardRepository, UpdateCardRotation>(
          update: (_, repository, __) => UpdateCardRotation(repository),
        ),

        // Provider
        ChangeNotifierProxyProvider4<GetCapturedCards, GetAvailableCards,
            CaptureCard, UpdateCardRotation, ARCardProvider>(
          create: (_) => ARCardProvider(
            getCapturedCards: GetCapturedCards(
              ARCardRepositoryImpl(
                localDataSource: ARCardLocalDataSource(),
              ),
            ),
            getAvailableCards: GetAvailableCards(
              ARCardRepositoryImpl(
                localDataSource: ARCardLocalDataSource(),
              ),
            ),
            captureCard: CaptureCard(
              ARCardRepositoryImpl(
                localDataSource: ARCardLocalDataSource(),
              ),
            ),
            updateCardRotation: UpdateCardRotation(
              ARCardRepositoryImpl(
                localDataSource: ARCardLocalDataSource(),
              ),
            ),
          ),
          update: (_, getCaptured, getAvailable, capture, updateRotation, previous) =>
              previous ?? ARCardProvider(
                getCapturedCards: getCaptured,
                getAvailableCards: getAvailable,
                captureCard: capture,
                updateCardRotation: updateRotation,
              ),
        ),
      ],
      child: MaterialApp(
        title: 'The Adventures Of Quíbar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
