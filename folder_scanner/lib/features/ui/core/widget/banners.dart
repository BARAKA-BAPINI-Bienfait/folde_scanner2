import 'package:material_ui/material_ui.dart';

class NoticeBanner extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onClose;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NoticeBanner({
    super.key,
    required this.text,
    required this.icon,
    required this.background,
    required this.foreground,
    this.onClose,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        //borderRadius: BorderRadius.circular(12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: foreground, fontSize: 13),
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: TextStyle(
                  color: foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor: foreground,
                ),
              ),
            ),
          ],
          if (onClose != null) ...[
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onClose,
              child: Icon(Icons.close, color: foreground, size: 16),
            ),
          ],
        ],
      ),
    );
  }
}
