enum Phase { wait, count, play, round, over }

class MatchResult {
  final int score, opponentScore;
  const MatchResult(this.score, this.opponentScore);
  bool get won => score > opponentScore;
}

class MatchState {
  final int hp, opponentHp, ammo, score, opponentScore, left;
  final bool loading, ready, opponentOnline;
  final Phase phase;
  const MatchState({
    this.hp = 100,
    this.opponentHp = 100,
    this.ammo = 12,
    this.score = 0,
    this.opponentScore = 0,
    this.left = 0,
    this.loading = false,
    this.ready = false,
    this.opponentOnline = true,
    this.phase = Phase.play,
  });
  MatchResult get result => MatchResult(score, opponentScore);
  factory MatchState.fromJson(Map<String, dynamic> m) {
    final i = m['i'];
    if (i is! int || i < 0 || i > 1)
      throw const FormatException('Oyuncu sırası geçersiz');
    int value(String name, int index, int limit) {
      final a = m[name];
      if (a is! List ||
          a.length != 2 ||
          a[index] is! int ||
          a[index] < 0 ||
          a[index] > limit)
        throw FormatException(name);
      return a[index];
    }

    bool flag(String name, int index) {
      final a = m[name];
      if (a is! List || a.length != 2 || a[index] is! bool)
        throw FormatException(name);
      return a[index];
    }

    final phase = Phase.values.where((p) => p.name == m['phase']).firstOrNull;
    if (phase == null || m['left'] is! int)
      throw const FormatException('Maç durumu geçersiz');
    return MatchState(
      hp: value('hp', i, 100),
      opponentHp: value('hp', 1 - i, 100),
      ammo: value('ammo', i, 12),
      score: value('wins', i, 3),
      opponentScore: value('wins', 1 - i, 3),
      loading: flag('loading', i),
      ready: flag('ready', i),
      opponentOnline: flag('online', 1 - i),
      phase: phase,
      left: m['left'],
    );
  }
}
