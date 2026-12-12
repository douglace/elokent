class VoiceTake {
  VoiceTake.fromRow(Map<String, Object?> row)
    : id = row['id'] as int,
      slug = row['slug'] as String,
      date = DateTime.fromMillisecondsSinceEpoch(row['captured'] as int),
      first = row['first_take'] == 1,
      latest = row['latest'] == 1,
      best = row['best'] == 1;
  final int id;
  final String slug;
  final DateTime date;
  final bool first, latest, best;
}
