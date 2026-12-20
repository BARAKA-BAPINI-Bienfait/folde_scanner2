import 'package:folder_scanner/features/ui/core/themes/default.dart';
import 'package:material_ui/material_ui.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  const CustomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.color = DefaultColors.card,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
      child: child,
    );
  }
}

// Carte de compteur : « Vulnérables 2 », « Sains 1 », etc.
class CounterCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color iconBackground;
  final Color valueColor;

  const CounterCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconBackground,
    this.valueColor = DefaultColors.ink,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,

                    fontWeight: FontWeight.w600,
                  ),
                ),
                //const SizedBox(height: 6),
                const SizedBox(height: 2),
                Text(
                  "$value",
                  style: TextStyle(
                    color: valueColor,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              //color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
        ],
      ),
    );
  }
}

class IconCircle extends StatelessWidget {
  final IconData icon;
  const IconCircle({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        // color: DefaultColors.border,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: DefaultColors.accent, size: 25),
    );
  }
}
