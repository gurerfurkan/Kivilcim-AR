import 'package:flutter/material.dart';
import 'screens/game_screen.dart';
import 'services/room_service.dart';
import 'models/match.dart';
import 'data.dart';
import 'home.dart';
import 'lobby.dart';

void main() {
  const key = String.fromEnvironment('ROOM_KEY');
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff69ffcd),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xff0d1924),
      ),
      home:
          key.isEmpty
              ? DuelHome(GameAdapter())
              : GameScreen(room: RoomService(key)),
    ),
  );
}

class GameAdapter implements DuelService {
  @override
  String get label => 'Özel düello  •  1’e 1';
  @override
  Future<String> enter(String name, String? code) async =>
      code ?? RoomService.newId();
  // GameScreen owns and disposes the room client.
  @override
  Future<void> leave(String code) async {}
  @override
  Future<Score?> ready(
    BuildContext context,
    String code,
    Options options,
  ) async {
    final clock = Stopwatch()..start();
    final result = await Navigator.of(context).push<MatchResult>(
      MaterialPageRoute(
        builder:
            (route) => GameScreen(
              room: code.isEmpty ? null : RoomService(code),
              vibration: options.vibration,
              sound: options.sound,
              sensitivity: options.sensitivity,
              onFinished: (score) => Navigator.pop(route, score),
            ),
      ),
    );
    if (result == null) return null;
    return Score(
      code.isEmpty ? 'Alıştırma' : 'Özel düello',
      result.score,
      result.opponentScore,
      clock.elapsed.inSeconds,
      DateTime.now(),
    );
  }
}
