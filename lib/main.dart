import 'package:flutter/material.dart';
import 'screens/game_screen.dart';
import 'services/room_service.dart';

void main() {
  const key = String.fromEnvironment('ROOM_KEY');
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: GameScreen(room: key.isEmpty ? null : RoomService(key)),
    ),
  );
}
