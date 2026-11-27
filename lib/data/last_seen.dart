String lastSeenText(int? millis, {DateTime? now}) {
  if (millis == null) return 'never seen';

  final current = now ?? DateTime.now();
  final seen = DateTime.fromMillisecondsSinceEpoch(millis);
  final diff = current.difference(seen);

  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  return '${diff.inDays} d ago';
}