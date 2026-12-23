import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/match.dart';
import '../services/room_service.dart';

/// Tek isteği işler. Kesilen atış isteklerini otomatik tekrarlamaz.
class MatchController extends ChangeNotifier {
  final RoomService? room;
  MatchState state = const MatchState();
  Timer? _timer;
  bool _closed = false, _busy = false, paused = false;
  String? error;
  String? _pending;
  bool _hit = false;
  MatchController(this.room) {
    if (room != null) {
      state = const MatchState(phase: Phase.wait, opponentOnline: false);
      send('join');
    }
  }
  void send(String action, {bool hit = false}) {
    if (_closed) return;
    if (action == 'pause') paused = true;
    if (action == 'ready') paused = false;
    if (paused && action != 'pause') return;
    if (room == null) {
      _practice(action, hit);
      return;
    }
    if (_busy) {
      if (action != 'poll' &&
          (_pending == null || action == 'pause' || action == 'ready')) {
        _pending = action;
        _hit = hit;
      }
      return;
    }
    _timer?.cancel();
    _sync(action, hit);
  }

  Future<void> _sync(String a, bool hit) async {
    _busy = true;
    try {
      final value = await room!.request(a, hit: hit);
      if (_closed) return;
      state = value;
      error = null;
    } on RoomFull {
      error = 'Oda dolu';
    } catch (_) {
      error = 'Bağlantı kesildi';
    } finally {
      _busy = false;
      if (!_closed) {
        notifyListeners();
        final cmd = _pending;
        _pending = null;
        if (cmd != null && error == null) {
          send(cmd, hit: _hit);
        } else if (!paused && error == null) {
          _timer = Timer(const Duration(milliseconds: 350), () => send('poll'));
        }
      }
    }
  }

  void _practice(String a, bool hit) {
    final old = state;
    if (a == 'pause') {
      notifyListeners();
      return;
    }
    if (a == 'ready' && old.phase == Phase.over) {
      state = const MatchState();
    }
    if (old.phase == Phase.play && !paused && !old.loading) {
      if (a == 'fire' && old.ammo > 0) {
        final hp = old.opponentHp - (hit ? 25 : 0);
        final points = old.score + (hp == 0 ? 1 : 0);
        state = MatchState(
          ammo: old.ammo - 1,
          opponentHp: hp,
          score: points,
          phase:
              hp > 0
                  ? Phase.play
                  : points == 3
                  ? Phase.over
                  : Phase.round,
        );
        if (state.phase == Phase.round)
          _timer = Timer(const Duration(seconds: 1), () {
            state = MatchState(score: points);
            notifyListeners();
          });
      }
      if (state.phase == Phase.play &&
          ((a == 'load' && old.ammo < 12) || state.ammo == 0)) {
        final current = state;
        state = MatchState(
          score: current.score,
          opponentHp: current.opponentHp,
          ammo: current.ammo,
          loading: true,
        );
        _timer = Timer(const Duration(milliseconds: 1500), () {
          state = MatchState(
            score: current.score,
            opponentHp: current.opponentHp,
          );
          notifyListeners();
        });
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    room?.close();
    super.dispose();
  }
}
