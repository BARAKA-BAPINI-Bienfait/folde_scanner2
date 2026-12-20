import 'package:folder_scanner/features/ui/core/app_navigation.dart';
import 'package:folder_scanner/features/ui/core/scan_session.dart';
import 'package:folder_scanner/features/ui/core/themes/default.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final navigation = GetIt.instance<AppNavigation>();
    final session = GetIt.instance<ScanSession>();

    return Container(
      width: 220,
      height: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DefaultColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge([navigation, session]),
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Logo(),
              const SizedBox(height: 28),
              _NavItem(
                icon: Icons.radar,
                label: "Scan",
                selected: navigation.index == 0,
                onTap: () => navigation.goTo(0),
              ),
              const SizedBox(height: 6),
              _NavItem(
                icon: Icons.fact_check_outlined,
                label: "Résultats",
                selected: navigation.index == 1,
                badge: session.report?.results.length,
                onTap: () => navigation.goTo(1),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: DefaultColors.accent,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.shield_outlined,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "VulnScan",
              style: TextStyle(
                color: DefaultColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              "Audit local",
              style: TextStyle(color: DefaultColors.muted, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final int? badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final count = badge ?? 0;
    return Material(
      color: selected ? DefaultColors.card : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? DefaultColors.accent : DefaultColors.field,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: selected ? Colors.white : DefaultColors.muted,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? DefaultColors.ink : DefaultColors.muted,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: DefaultColors.border,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "$count",
                    style: const TextStyle(
                      color: DefaultColors.ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
