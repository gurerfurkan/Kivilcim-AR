import '../lib/data.dart';

void main() {
  assert(nickname('   ') != null);
  assert(nickname('Nisa') == null);
  assert(roomCode('0123456789abcdef0123456789abcdef') == null);
  assert(roomCode('123ab5') != null);
  assert(roomCode('1234567') != null);
  var p = const Profile(Options(false, true, 0));
  for (int i = 0; i < 60; i++) {
    p = p.add(Score('Rakip', i, 2, 122, DateTime(2026)));
  }
  final r = Profile.read(p.encode());
  assert(!r.options.sound && r.options.vibration && r.options.sensitivity == 0);
  assert(r.scores.length == 50);
  assert(r.scores.first.own == 59);
  assert(r.scores.first.duration == '2:02');
  assert(r.scores.first.title == 'Kazandın');
  assert(Profile.read(null).scores.isEmpty);
  try {
    Profile.read('{');
    throw StateError('invalid');
  } on FormatException {}
  print('OK');
}
