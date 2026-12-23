import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'core/storage/app_storage.dart';
import 'superwall_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.instance.load();
  configureSuperwall();
  runApp(const AlohaApp());
}
