import 'package:file_selector/file_selector.dart';
import 'package:folder_scanner/features/domain/entities/scan_progress.dart';
import 'package:folder_scanner/features/ui/core/app_navigation.dart';
import 'package:folder_scanner/features/ui/core/themes/default.dart';
import 'package:folder_scanner/features/ui/core/ui_utils/ui_utils.dart';
import 'package:folder_scanner/features/ui/core/widget/badges.dart';
import 'package:folder_scanner/features/ui/core/widget/banners.dart';
import 'package:folder_scanner/features/ui/core/widget/custom_card.dart';
import 'package:folder_scanner/features/ui/page/scan/scan_page_view_model.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final viewModel = GetIt.instance<ScanPageViewModel>();

  @override
  void initState() {
    super.initState();
    viewModel.init();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Analyse des logiciels",
            style: TextStyle(
              color: DefaultColors.ink,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Détectez les applications vulnérables en comparant les dossiers "
            "d'installation aux signatures locales",
            style: TextStyle(color: DefaultColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 20),
          _Banners(viewModel: viewModel),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _SignaturesCard(viewModel: viewModel)),
                const SizedBox(width: 20),
                Expanded(child: _FolderCard(viewModel: viewModel)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _ActionCard(viewModel: viewModel),
        ],
      ),
    );
  }
}

class _Banners extends StatelessWidget {
  final ScanPageViewModel viewModel;
  const _Banners({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Column(
          children: [
            if (viewModel.syncStatus == SyncStatus.notInitialized) ...[
              const NoticeBanner(
                text: "Aucune signature disponible, veuillez d'abord mettre à jour",
                icon: Icons.info_outline,
                background: DefaultColors.infoBg,
                foreground: DefaultColors.infoFg,
              ),
              const SizedBox(height: 16),
            ],
            if (viewModel.showSyncError) ...[
              NoticeBanner(
                text: "Impossible de se synchroniser, la copie locale est utilisée",
                icon: Icons.cloud_off_outlined,
                background: DefaultColors.warningBg,
                foreground: DefaultColors.warningFg,
                onClose: viewModel.dismissSyncError,
              ),
              const SizedBox(height: 16),
            ],
            if (viewModel.scanError != null) ...[
              NoticeBanner(
                text: viewModel.scanError!,
                icon: Icons.error_outline,
                background: DefaultColors.warningBg,
                foreground: DefaultColors.warningFg,
              ),
              const SizedBox(height: 16),
            ],
          ],
        );
      },
    );
  }
}

class _SignaturesCard extends StatelessWidget {
  final ScanPageViewModel viewModel;
  const _SignaturesCard({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final count = viewModel.signatureCount;
        final lastSync = viewModel.lastSync;
        return CustomCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconCircle(icon: Icons.storage_outlined),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "Signatures",
                      style: TextStyle(
                        color: DefaultColors.inkerwhi,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SyncBadge(status: viewModel.syncStatus),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: DefaultColors.field,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "$count signature${count > 1 ? "s" : ""} en local",
                      style: const TextStyle(
                        color: DefaultColors.inkerwhi,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Dernière mise à jour : "
                      "${lastSync == null ? "Jamais" : formatDateTime(lastSync)}",
                      style: const TextStyle(
                        color: DefaultColors.inkerwhi,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Spacer(),
              Align(
                alignment: Alignment.centerRight,
                child: _UpdateButton(viewModel: viewModel),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FolderCard extends StatelessWidget {
  final ScanPageViewModel viewModel;
  const _FolderCard({required this.viewModel});

  Future<void> _browse() async {
    final path = await getDirectoryPath();
    if (path != null) viewModel.selectFolder(path);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final path = viewModel.selectedPath;
        final enabled = viewModel.canChangeFolder;
        return CustomCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  IconCircle(icon: Icons.folder_open_outlined),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Dossier à scanner",
                          style: TextStyle(
                            color: DefaultColors.inkerwhi,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "Répertoire racine des logiciels installés",
                          style: TextStyle(
                            color: DefaultColors.inkerwhi,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: DefaultColors.field,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        path ?? "Aucun dossier choisi",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          //fontFamily: "JetBrainsMono",
                          fontFamily: "Inter",
                          fontSize: 13,
                          color: path == null
                              ? DefaultColors.muted
                              : DefaultColors.inkerwhi,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: enabled && path != null
                        ? viewModel.clearFolder
                        : null,
                    icon: const Icon(Icons.close, size: 16),
                    style: IconButton.styleFrom(
                      backgroundColor: DefaultColors.border,
                      foregroundColor: DefaultColors.ink,
                      disabledBackgroundColor: DefaultColors.field,
                      disabledForegroundColor: DefaultColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Spacer(),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Sous-dossiers inclus automatiquement",
                      style: TextStyle(
                        color: DefaultColors.inkerwhi,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: enabled ? _browse : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: DefaultColors.border,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: DefaultColors.field,
                      disabledForegroundColor: DefaultColors.muted,
                    ),
                    icon: const Icon(Icons.folder_open, size: 16),
                    label: const Text("Parcourir"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UpdateButton extends StatelessWidget {
  final ScanPageViewModel viewModel;
  const _UpdateButton({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final highlighted = viewModel.syncStatus == SyncStatus.notInitialized;
    return FilledButton.icon(
      onPressed: viewModel.canSync ? viewModel.synchronize : null,
      style: FilledButton.styleFrom(
        backgroundColor: highlighted
            ? DefaultColors.accent
            : DefaultColors.border,
        foregroundColor: Colors.white,
        disabledBackgroundColor: DefaultColors.field,
        disabledForegroundColor: DefaultColors.muted,
      ),
      icon: viewModel.isSyncing
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.sync, size: 16),
      label: const Text("Mettre à jour"),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final ScanPageViewModel viewModel;
  const _ActionCard({required this.viewModel});

  Future<void> _start() async {
    final completed = await viewModel.startScan();
    if (completed) GetIt.instance<AppNavigation>().goTo(1);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => viewModel.isScanning ? _scanning() : _ready(),
    );
  }

  Widget _ready() {
    final count = viewModel.signatureCount;
    final String title;
    final String subtitle;
    if (count == 0) {
      title = "Signatures requises";
      subtitle = "Veuillez mettre à jour la base de signatures avant de lancer une analyse.";
    } else if (viewModel.selectedPath == null) {
      title = "Dossier requis";
      subtitle = "Choisissez le dossier à scanner avant de lancer l'analyse.";
    } else {
      title = "Prêt pour l'analyse";
      subtitle =
          "Le scan compare l'arborescence du dossier sélectionné "
          "${count == 1 ? "à la signature locale" : "aux $count signatures locales"}.";
    }

    return CustomCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: DefaultColors.inkerwhi,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: DefaultColors.inkerwhi,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          FilledButton.icon(
            onPressed: viewModel.canScan ? _start : null,
            style: FilledButton.styleFrom(
              backgroundColor: DefaultColors.accent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: DefaultColors.field,
              disabledForegroundColor: DefaultColors.inkerwhi,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            ),
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text("Lancer le scan"),
          ),
        ],
      ),
    );
  }

  Widget _scanning() {
    final progress = viewModel.progress ?? const ScanProgress();
    final percent = (progress.fraction * 100).round();
    final folder = progress.currentFolder;
    final detail = progress.total == 0
        ? "Préparation de l'analyse..."
        : "${progress.scanned} / ${progress.total} dossiers analysés ($percent %)";

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconCircle(icon: Icons.search),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      folder.isEmpty
                          ? "Analyse en cours"
                          : "Analyse en cours : $folder...",
                      style: const TextStyle(
                        color: DefaultColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: const TextStyle(
                        color: DefaultColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              OutlinedButton.icon(
                onPressed: viewModel.isCancelling ? null : viewModel.cancelScan,
                style: OutlinedButton.styleFrom(
                  foregroundColor: DefaultColors.inkerwhi,
                  side: const BorderSide(color: DefaultColors.border),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                icon: const Icon(Icons.close, size: 16),
                label: Text(
                  viewModel.isCancelling ? "Annulation..." : "Annuler",
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.total == 0 ? null : progress.fraction,
              minHeight: 8,
              color: DefaultColors.inkerwhi,
              backgroundColor: DefaultColors.field,
            ),
          ),
        ],
      ),
    );
  }
}
