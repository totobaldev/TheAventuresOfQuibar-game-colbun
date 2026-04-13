import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/ar_card_model.dart';

Future<void> initHive() async {
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  Hive.registerAdapter(ARCardModelAdapter());
}
