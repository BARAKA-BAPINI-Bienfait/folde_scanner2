import 'package:material_ui/material_ui.dart';
import 'package:window_manager/legacy.dart';

Future<void> initWindow() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  await windowManager.waitUntilReadyToShow(
    const WindowOptions(
      title: "FoldScan",
      //size: Size(1280, 800),
      size: Size(1280, 720),
      minimumSize: Size(1100, 700),
      center: true,
    ),
    () async {
      await windowManager.show();
      await windowManager.focus();
    },
  );
}
