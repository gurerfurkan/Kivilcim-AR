import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/match.dart';

class RoomFull implements Exception {}

class RoomService {
  final String key, id;
  final http.Client client;
  static final endpoint = Uri.https(
    'kivilcim-ikili-72gf.purposefulaccordion16.chatgpt.site',
    '/game',
  );
  static String newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  RoomService(this.key, {String? playerId, http.Client? transport})
    : client = transport ?? http.Client(),
      id = playerId ?? newId() {
    if (![id, key].every(RegExp(r'^[a-f0-9]{32}$').hasMatch))
      throw const FormatException('Geçersiz oda veya oyuncu anahtarı');
  }
  Future<MatchState> request(String action, {bool hit = false}) async {
    final response = await client
        .post(
          endpoint,
          headers: {'content-type': 'application/json'},
          body: jsonEncode({'key': key, 'id': id, 'a': action, 'hit': hit}),
        )
        .timeout(const Duration(seconds: 6));
    if (response.statusCode == 409) throw RoomFull();
    if (response.statusCode != 200)
      throw http.ClientException('Bağlantı hatası');
    return MatchState.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  void close() => client.close();
}
