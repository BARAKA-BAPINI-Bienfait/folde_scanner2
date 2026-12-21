import 'package:folder_scanner/features/ui/core/app_navigation.dart';
import 'package:folder_scanner/features/ui/core/themes/default.dart';
import 'package:folder_scanner/features/ui/core/widget/sidebar.dart';
import 'package:folder_scanner/features/ui/page/results/results_page.dart';
import 'package:folder_scanner/features/ui/page/scan/scan_page.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final navigation = GetIt.instance<AppNavigation>();
    return Scaffold(
      body: Row(
        children: [
          const Sidebar(),
          // const SizedBox(width: 16),

          Expanded(
            child: Container(
              //decoration: BoxDecoration(color: DefaultColors.surface),
              decoration: BoxDecoration(color: DefaultColors.background),
              child: ListenableBuilder(
                listenable: navigation,
                builder: (context, _) => IndexedStack(
                  index: navigation.index,
                  children: const [ScanPage(), ResultsPage()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// class AppShell extends StatelessWidget {
//   const AppShell({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final navigation = GetIt.instance<AppNavigation>();
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           children: [
//             const Sidebar(),
//             const SizedBox(width: 16),

//             Expanded(
//               child: Container(
//                 decoration: BoxDecoration(color: DefaultColors.surface),
//                 child: ListenableBuilder(
//                   listenable: navigation,
//                   builder: (context, _) => IndexedStack(
//                     index: navigation.index,
//                     children: const [ScanPage(), ResultsPage()],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
