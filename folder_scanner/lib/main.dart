import 'package:folder_scanner/config/service_locator.dart';
import 'package:folder_scanner/config/window_config.dart';
import 'package:folder_scanner/features/ui/core/themes/default.dart';
import 'package:folder_scanner/features/ui/core/widget/app_shell.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  await initWindow();
  await initSl();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: "Inter",
        scaffoldBackgroundColor: DefaultColors.background,
      ),
      title: "FoldScan",
      home: const AppShell(),
    ),
  );
}
