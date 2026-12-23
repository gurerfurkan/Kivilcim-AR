import 'dart:convert';

String? nickname(String? s) {
  final n = (s ?? '').trim();
  return n.runes.length < 2 || n.runes.length > 16
      ? '2–16 karakter girin'
      : null;
}

String? roomCode(String? s) =>
    RegExp(r'^[0-9a-f]{32}$').hasMatch((s ?? '').trim())
        ? null
        : '32 karakterlik oda anahtarını girin';

class Options {
  final bool sound, vibration;
  final int sensitivity;
  const Options([
    this.sound = true,
    this.vibration = true,
    this.sensitivity = 50,
  ]);
}

class Score {
  final String rival;
  final int own, other, seconds;
  final DateTime date;
  Score(this.rival, this.own, this.other, this.seconds, this.date);
  String get title =>
      own == other
          ? 'Berabere'
          : own > other
          ? 'Kazandın'
          : 'Kaybettin';
  String get duration =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  List<Object> encode() => [rival, own, other, seconds, date.toIso8601String()];
  factory Score.read(List row) =>
      Score(row[0], row[1], row[2], row[3], DateTime.parse(row[4]));
}

class Profile {
  final Options options;
  final List<Score> scores;
  const Profile([this.options = const Options(), this.scores = const []]);
  Profile add(Score s) => Profile(options, [s, ...scores.take(49)]);
  String encode() => jsonEncode({
    'sound': options.sound,
    'vibration': options.vibration,
    'level': options.sensitivity,
    'rows': scores.map((s) => s.encode()).toList(),
  });
  factory Profile.read(String? raw) {
    if (raw == null) return const Profile();
    try {
      final m = jsonDecode(raw);
      return Profile(
        Options(
          m['sound'],
          m['vibration'],
          (m['level'] as int).clamp(0, 100).toInt(),
        ),
        [for (final r in m['rows']) Score.read(r)],
      );
    } catch (_) {
      throw const FormatException('Yerel kayıt okunamadı');
    }
  }
}
