String formatDateTime(DateTime date) {
  final local = date.toLocal();
  String two(int n) => n.toString().padLeft(2, "0");
  return "${two(local.day)}/${two(local.month)}/${local.year} "
      "à ${two(local.hour)}:${two(local.minute)}";
}
