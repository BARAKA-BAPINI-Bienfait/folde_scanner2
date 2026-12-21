import 'package:folder_scanner/features/domain/entities/scan_result.dart';
import 'package:folder_scanner/features/domain/entities/vulnerability.dart';
import 'package:folder_scanner/features/ui/core/themes/default.dart';
import 'package:folder_scanner/features/ui/page/scan/scan_page_view_model.dart';
import 'package:material_ui/material_ui.dart';

class StatusBadge extends StatelessWidget {
  final String text;
  //final Color background;
  final Color foreground;

  const StatusBadge({
    super.key,
    required this.text,
    //required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        //color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// Gravité d'une faille : Critique, Élevée, Moyenne, Faible
class SeverityBadge extends StatelessWidget {
  final Severity severity;
  const SeverityBadge({super.key, required this.severity});

  @override
  Widget build(BuildContext context) {
    switch (severity) {
      case Severity.critical:
        return const StatusBadge(
          text: "Critique",
          //background: DefaultColors.danger,
          foreground: Colors.white,
        );
      case Severity.high:
        return const StatusBadge(
          text: "Élevée",
          //background: DefaultColors.warningBg,
          foreground: DefaultColors.warningFg,
        );
      case Severity.medium:
        return const StatusBadge(
          text: "Moyenne",
          //background: DefaultColors.border,
          foreground: DefaultColors.ink,
        );
      case Severity.low:
        return const StatusBadge(
          text: "Faible",
          //background: DefaultColors.border,
          foreground: DefaultColors.muted,
        );
    }
  }
}

// État d'un logiciel reconnu : Vulnérable ou Sain
class ScanStatusBadge extends StatelessWidget {
  final ScanStatus status;
  const ScanStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ScanStatus.vulnerable:
        return const StatusBadge(
          text: "Vulnérable",
          //background: DefaultColors.dangerBg,
          foreground: DefaultColors.dangerFg,
        );
      case ScanStatus.safe:
        return const StatusBadge(
          text: "Sain",
          //background: DefaultColors.successBg,
          foreground: DefaultColors.successFg,
        );
    }
  }
}

// État de la copie locale : À jour, Copie locale, Non initialisée
class SyncBadge extends StatelessWidget {
  final SyncStatus status;
  const SyncBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case SyncStatus.upToDate:
        return const StatusBadge(
          text: "À jour",
          // background: DefaultColors.successBg,
          foreground: DefaultColors.successFg,
        );
      case SyncStatus.localCopy:
        return const StatusBadge(
          text: "Copie locale",
          //background: DefaultColors.warningBg,
          foreground: DefaultColors.warningFg,
        );
      case SyncStatus.notInitialized:
        return const StatusBadge(
          text: "Non initialisée",
          //background: DefaultColors.border,
          foreground: DefaultColors.muted,
        );
    }
  }
}
