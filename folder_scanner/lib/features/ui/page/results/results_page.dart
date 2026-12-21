import 'package:folder_scanner/features/domain/entities/scan_result.dart';
import 'package:folder_scanner/features/domain/entities/vulnerability.dart';
import 'package:folder_scanner/features/ui/core/app_navigation.dart';
import 'package:folder_scanner/features/ui/core/themes/default.dart';
import 'package:folder_scanner/features/ui/core/ui_utils/ui_utils.dart';
import 'package:folder_scanner/features/ui/core/widget/badges.dart';
import 'package:folder_scanner/features/ui/core/widget/banners.dart';
import 'package:folder_scanner/features/ui/core/widget/custom_card.dart';
import 'package:folder_scanner/features/ui/page/results/results_page_view_model.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = GetIt.instance<ResultsPageViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (!viewModel.hasReport) return const _NoScanYet();
        return Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(viewModel: viewModel),
              const SizedBox(height: 20),
              _Counters(viewModel: viewModel),
              const SizedBox(height: 16),
              if (viewModel.hasUnreadable) ...[
                NoticeBanner(
                  text: _unreadableText(viewModel.unreadableCount),
                  icon: Icons.warning_amber_rounded,
                  background: DefaultColors.warningBg,
                  foreground: DefaultColors.warningFg,
                  actionLabel: "Voir les dossiers",
                  onAction: () =>
                      _showUnreadable(context, viewModel.unreadablePaths),
                ),
                const SizedBox(height: 16),
              ],
              Expanded(
                child: viewModel.isEmpty
                    ? const _EmptyState()
                    : _Browser(viewModel: viewModel),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _unreadableText(int count) => count == 1
    ? "1 dossier n'a pas pu être lu (permission refusée). "
          "Les résultats peuvent être incomplets."
    : "$count dossiers n'ont pas pu être lus (permission refusée). "
          "Les résultats peuvent être incomplets.";

void _showUnreadable(BuildContext context, List<String> paths) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: DefaultColors.card,
      title: const Text(
        "Dossiers illisibles",
        style: TextStyle(color: DefaultColors.ink, fontSize: 18),
      ),
      content: SizedBox(
        width: 560,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final path in paths)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: SelectableText(
                  path,
                  style: const TextStyle(
                    fontFamily: "JetBrainsMono",
                    fontSize: 12,
                    color: DefaultColors.ink,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Fermer"),
        ),
      ],
    ),
  );
}

class _Header extends StatelessWidget {
  final ResultsPageViewModel viewModel;
  const _Header({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final report = viewModel.report!;
    final scannedAt = report.scannedAt;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Résultats de l'analyse",
                style: TextStyle(
                  color: DefaultColors.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    color: DefaultColors.muted,
                    fontSize: 13,
                  ),
                  children: [
                    const TextSpan(text: "Dossier analysé : "),
                    TextSpan(
                      text: report.scannedPath,
                      style: const TextStyle(
                        fontFamily: "JetBrainsMono",
                        color: DefaultColors.ink,
                      ),
                    ),
                    if (scannedAt != null)
                      TextSpan(text: " — ${formatDateTime(scannedAt)}"),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        const _NewScanButton(),
      ],
    );
  }
}

class _Counters extends StatelessWidget {
  final ResultsPageViewModel viewModel;
  const _Counters({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CounterCard(
            label: "Vulnérables",
            value: viewModel.vulnerableCount,
            icon: Icons.gpp_bad_outlined,
            color: DefaultColors.dangerFg,
            iconBackground: DefaultColors.dangerBg,
            valueColor: DefaultColors.dangerFg,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CounterCard(
            label: "Sains",
            value: viewModel.safeCount,
            icon: Icons.verified_user_outlined,
            color: DefaultColors.successFg,
            iconBackground: DefaultColors.successBg,
            valueColor: DefaultColors.successFg,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CounterCard(
            label: "Dossiers inconnus",
            value: viewModel.unknownCount,
            icon: Icons.folder_off_outlined,
            color: DefaultColors.muted,
            iconBackground: DefaultColors.border,
          ),
        ),
        if (viewModel.hasUnreadable) ...[
          const SizedBox(width: 16),
          Expanded(
            child: CounterCard(
              label: "Dossiers illisibles",
              value: viewModel.unreadableCount,
              icon: Icons.warning_amber_rounded,
              color: DefaultColors.warningFg,
              iconBackground: DefaultColors.warningBg,
              valueColor: DefaultColors.warningFg,
            ),
          ),
        ],
      ],
    );
  }
}

class _NewScanButton extends StatelessWidget {
  final String label;
  const _NewScanButton({this.label = "Nouveau scan"});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => GetIt.instance<AppNavigation>().goTo(0),
      style: FilledButton.styleFrom(
        backgroundColor: DefaultColors.accent,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      icon: const Icon(Icons.refresh, size: 18),
      label: Text(label),
    );
  }
}

// Scan terminé, mais aucun logiciel connu trouvé
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: CustomCard(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            IconCircle(icon: Icons.manage_search),
            SizedBox(height: 16),
            Text(
              "Aucun logiciel connu trouvé",
              style: TextStyle(
                color: DefaultColors.inkerwhi,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            SizedBox(
              width: 420,
              child: Text(
                "Aucun dossier analysé ne correspond aux signatures connues. "
                "Vérifiez le chemin sélectionné ou mettez à jour la base de signatures.",
                textAlign: TextAlign.center,
                style: TextStyle(color: DefaultColors.inkerwhi, fontSize: 13),
              ),
            ),
            SizedBox(height: 20),
            _NewScanButton(),
          ],
        ),
      ),
    );
  }
}

// Aucun scan n'a encore eu lieu depuis le démarrage
class _NoScanYet extends StatelessWidget {
  const _NoScanYet();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconCircle(icon: Icons.fact_check_outlined),
          SizedBox(height: 16),
          Text(
            "Aucun scan effectué",
            style: TextStyle(
              color: DefaultColors.inkerwhi,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Lancez une analyse depuis la page Scan pour voir les résultats ici.",
            style: TextStyle(color: DefaultColors.inkerwhi, fontSize: 13),
          ),
          SizedBox(height: 20),
          _NewScanButton(label: "Aller au scan"),
        ],
      ),
    );
  }
}

// La liste à gauche, le détail à droite
class _Browser extends StatelessWidget {
  final ResultsPageViewModel viewModel;
  const _Browser({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 420, child: _ListPanel(viewModel: viewModel)),
        const SizedBox(width: 20),
        Expanded(child: _DetailPanel(result: viewModel.selectedResult)),
      ],
    );
  }
}

class _ListPanel extends StatelessWidget {
  final ResultsPageViewModel viewModel;
  const _ListPanel({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final results = viewModel.visibleResults;
    final selected = viewModel.selectedResult;
    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _FilterBar(current: viewModel.filter, onChanged: viewModel.setFilter),
          const SizedBox(height: 14),
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Text(
                      "Aucun logiciel dans ce filtre",
                      style: TextStyle(
                        color: DefaultColors.inkerwhi,
                        fontSize: 13,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final result = results[index];
                      return _ResultRow(
                        result: result,
                        selected: result == selected,
                        onTap: () => viewModel.select(result),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final ResultFilter current;
  final ValueChanged<ResultFilter> onChanged;
  const _FilterBar({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const labels = {
      ResultFilter.all: "Tous",
      ResultFilter.vulnerable: "Vulnérables",
      ResultFilter.safe: "Sains",
    };
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: DefaultColors.field,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final entry in labels.entries)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(entry.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: entry.key == current
                        ? DefaultColors.border
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      color: entry.key == current
                          ? DefaultColors.ink
                          : DefaultColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final ScanResult result;
  final bool selected;
  final VoidCallback onTap;

  const _ResultRow({
    required this.result,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final severity = result.highestSeverity;
    return Material(
      color: DefaultColors.field,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? DefaultColors.accent : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.softwareName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DefaultColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "v${result.version}",
                      style: const TextStyle(
                        fontFamily: "JetBrainsMono",
                        color: DefaultColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (severity != null) ...[
                SeverityBadge(severity: severity),
                const SizedBox(width: 6),
              ],
              ScanStatusBadge(status: result.status),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailPanel extends StatelessWidget {
  final ScanResult? result;
  const _DetailPanel({required this.result});

  @override
  Widget build(BuildContext context) {
    final current = result;
    if (current == null) {
      return const CustomCard(
        child: Center(
          child: Text(
            "Sélectionnez un logiciel pour voir son détail",
            style: TextStyle(color: DefaultColors.muted, fontSize: 13),
          ),
        ),
      );
    }

    final vulnerabilities = current.sortedVulnerabilities;
    return CustomCard(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: current.softwareName,
                              style: const TextStyle(
                                color: DefaultColors.inkerwhi,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: "  v${current.version}",
                              style: const TextStyle(
                                fontFamily: "JetBrainsMono",
                                color: DefaultColors.inkerwhi,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        current.foundPath,
                        style: const TextStyle(
                          fontFamily: "JetBrainsMono",
                          color: DefaultColors.inkerwhi,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                StatusBadge(
                  text:
                      "Correspondance : ${current.matchPercent.toStringAsFixed(0)} %",
                  //background: DefaultColors.border,
                  foreground: DefaultColors.ink,
                ),
                const SizedBox(width: 8),
                ScanStatusBadge(status: current.status),
              ],
            ),
            const Divider(color: DefaultColors.border, height: 32),
            if (vulnerabilities.isEmpty)
              const Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: DefaultColors.successFg,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Aucune faille connue pour cette version.",
                      style: TextStyle(
                        color: DefaultColors.successFg,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              )
            else ...[
              Text(
                "Vulnérabilités détectées (${vulnerabilities.length})",
                style: const TextStyle(
                  color: DefaultColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              for (final vulnerability in vulnerabilities) ...[
                _VulnerabilityCard(vulnerability: vulnerability),
                const SizedBox(height: 10),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _VulnerabilityCard extends StatelessWidget {
  final Vulnerability vulnerability;
  const _VulnerabilityCard({required this.vulnerability});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DefaultColors.field,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  vulnerability.cveId,
                  style: const TextStyle(
                    fontFamily: "JetBrainsMono",
                    color: DefaultColors.inkerwhi,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SeverityBadge(severity: vulnerability.severity),
            ],
          ),
          if (vulnerability.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              vulnerability.description,
              style: const TextStyle(color: DefaultColors.muted, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}
