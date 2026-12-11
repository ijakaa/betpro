String formatKickoff(DateTime dt) {
  final hour = dt.hour.toString().padLeft(2, '0');
  final min = dt.minute.toString().padLeft(2, '0');
  return '$hour:$min';
}
