import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kivilcim_ar/models/match.dart';
import 'package:kivilcim_ar/services/room_service.dart';
import 'package:kivilcim_ar/screens/game_screen.dart';

void main() {
  test('Oyuncu sırasına göre can ve skor ayrılır', () async {
    final room = RoomService(
      RoomService.newId(),
      transport: MockClient((r) async {
        expect(jsonDecode(r.body)['a'], 'fire');
        return http.Response(
          jsonEncode({
            'i': 1,
            'hp': [75, 100],
            'ammo': [10, 11],
            'wins': [1, 2],
            'phase': 'play',
            'left': 0,
            'ready': [true, true],
            'online': [true, true],
            'loading': [false, false],
          }),
          200,
        );
      }),
    );
    final s = await room.request('fire', hit: true);
    expect(s.hp, 100);
    expect(s.opponentHp, 75);
    expect(s.ammo, 11);
    expect(s.result.score, 2);
    room.close();
  });
  test(
    'Bozuk yanıt reddedilir',
    () => expect(() => MatchState.fromJson({'i': 3}), throwsFormatException),
  );
  test('Dolu odada üçüncü katılım reddedilir', () async {
    final r = RoomService(
      RoomService.newId(),
      transport: MockClient((_) async => http.Response('{}', 409)),
    );
    await expectLater(r.request('join'), throwsA(isA<RoomFull>()));
    r.close();
  });
  testWidgets('İsabet, duraklatma ve dolum', (t) async {
    await t.pumpWidget(const MaterialApp(home: GameScreen()));
    await t.tap(find.text('Etiketle'));
    await t.pump();
    expect(find.textContaining('RAKİP 75'), findsOneWidget);
    await t.tap(find.byTooltip('Duraklat'));
    await t.pump();
    await t.tap(find.text('Devam et'));
    await t.pump();
    await t.tap(find.textContaining('11/12'));
    await t.pump();
    expect(find.text('Doluyor…'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1600));
    expect(find.textContaining('12/12'), findsOneWidget);
  });
}
