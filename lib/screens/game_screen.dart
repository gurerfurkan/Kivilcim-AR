import 'dart:async';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/match.dart';
import '../providers/match_controller.dart';
import '../services/room_service.dart';
import '../services/motion.dart';

/// E3. Lobi oda servisini, sonuç ekranı ise onFinished geri çağrısını sağlar.
class GameScreen extends StatefulWidget {
  final RoomService? room;
  final bool vibration, sound;
  final int sensitivity;
  final ValueChanged<MatchResult>? onFinished;
  const GameScreen({
    super.key,
    this.room,
    this.onFinished,
    this.vibration = true,
    this.sound = true,
    this.sensitivity = 50,
  });
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final MatchController game;
  CameraController? camera;
  StreamSubscription? gyro;
  Timer? damage;
  bool red = false, opening = false;
  int health = 100, epoch = 0;
  Offset target = Offset.zero;
  final clock = Stopwatch()..start();
  int last = -500;
  static const mint = Color(0xff69ffcd);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = MatchController(widget.room)..addListener(update);
  }

  void update() {
    final s = game.state;
    if (s.hp < health) {
      red = true;
      if (widget.vibration) HapticFeedback.mediumImpact();
      damage?.cancel();
      damage = Timer(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => red = false);
      });
    }
    health = s.hp;
    setState(() {});
  }

  void message(String t) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  void stopCamera() {
    epoch++;
    opening = false;
    camera?.dispose();
    camera = null;
  }

  Future<void> video() async {
    if (opening) return;
    if (camera != null) {
      setState(stopCamera);
      return;
    }
    final ticket = ++epoch;
    setState(() => opening = true);
    CameraController? next;
    try {
      final list = await availableCameras();
      if (!mounted || ticket != epoch) return;
      final rear = list.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      next = CameraController(
        rear,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await next.initialize();
      if (!mounted || ticket != epoch) {
        await next.dispose();
        return;
      }
      camera = next;
    } catch (_) {
      await next?.dispose();
      if (ticket == epoch)
        message('Arka kamera açılamadı. Kamera iznini kontrol et.');
    } finally {
      if (mounted && ticket == epoch) setState(() => opening = false);
    }
  }

  void move(double x, double y) {
    if (!mounted || game.paused || game.state.phase != Phase.play) return;
    setState(
      () =>
          target = Offset(
            (target.dx + x * (0.5 + widget.sensitivity / 100))
                .clamp(-.6, .6)
                .toDouble(),
            (target.dy + y * (0.5 + widget.sensitivity / 100))
                .clamp(-.48, .48)
                .toDouble(),
          ),
    );
  }

  void motion() {
    if (gyro != null) {
      gyro?.cancel();
      setState(() => gyro = null);
      return;
    }
    setState(
      () =>
          gyro = listenForTurns(move, () {
            if (mounted) {
              setState(() => gyro = null);
              message('Sensör yok. Sürükleyerek nişan al.');
            }
          }),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      stopCamera();
      gyro?.cancel();
      gyro = null;
      game.send('pause');
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    damage?.cancel();
    gyro?.cancel();
    stopCamera();
    game.dispose();
    super.dispose();
  }

  void fire(bool hit) {
    final now = clock.elapsedMilliseconds;
    if (now - last < 310) return;
    last = now;
    if (widget.sound) SystemSound.play(SystemSoundType.click);
    game.send('fire', hit: hit);
    if (hit)
      setState(() => target = Offset(game.state.ammo.isEven ? 0.4 : -0.4, .18));
  }

  @override
  Widget build(BuildContext context) {
    final s = game.state;
    final active = game.error == null && !game.paused && s.phase == Phase.play;
    final title =
        game.error ??
        (game.paused
            ? 'Duraklatıldı'
            : switch (s.phase) {
              Phase.wait =>
                !s.opponentOnline
                    ? 'Rakip bekleniyor'
                    : s.ready
                    ? 'Rakip hazırlanıyor'
                    : 'Oda hazır',
              Phase.count => 'Başlıyor • ${(s.left / 1000).ceil()}',
              Phase.play => '',
              Phase.round => 'Raunt bitti',
              Phase.over => s.result.won ? 'Kazandın' : 'Maç bitti',
            });
    return Scaffold(
      backgroundColor: const Color(0xff081822),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, b) {
            final hit =
                math.sqrt(
                  math.pow(target.dx * b.maxWidth / 2, 2) +
                      math.pow(target.dy * b.maxHeight / 2, 2),
                ) <=
                31;
            return Stack(
              fit: StackFit.expand,
              children: [
                if (camera != null) Center(child: CameraPreview(camera!)),
                if (red) const ColoredBox(color: Color(0x99b41330)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate:
                      (d) => move(
                        d.delta.dx * 2 / b.maxWidth,
                        d.delta.dy * 2 / b.maxHeight,
                      ),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment(target.dx, target.dy),
                        child: Transform.translate(
                          offset: Offset(target.dx * 31, target.dy * 31),
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  hit
                                      ? mint.withAlpha(130)
                                      : Colors.orangeAccent.withAlpha(140),
                              border: Border.all(
                                color: hit ? mint : Colors.orange,
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Center(
                        child: Icon(
                          Icons.add,
                          size: 36,
                          color: Colors.white,
                          shadows: [Shadow(blurRadius: 6)],
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: ColoredBox(
                    color: Colors.black54,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Kamera',
                          onPressed: opening ? null : video,
                          icon: Icon(
                            Icons.videocam,
                            color: camera == null ? Colors.white : mint,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Jiroskop',
                          onPressed: motion,
                          icon: Icon(
                            Icons.screen_rotation,
                            color: gyro == null ? Colors.white : mint,
                          ),
                        ),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'CAN ${s.hp}     ${s.score} : ${s.opponentScore}     RAKİP ${s.opponentHp}',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ortala',
                          onPressed: () => setState(() => target = Offset.zero),
                          icon: const Icon(Icons.center_focus_strong),
                        ),
                        IconButton(
                          tooltip: 'Duraklat',
                          onPressed: active ? () => game.send('pause') : null,
                          icon: const Icon(Icons.pause),
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ColoredBox(
                    color: Colors.black54,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed:
                              active && !s.loading && s.ammo < 12
                                  ? () => game.send('load')
                                  : null,
                          child: Text(
                            s.loading ? 'Doluyor…' : '${s.ammo}/12 • Doldur',
                          ),
                        ),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.room == null
                                  ? 'ALIŞTIRMA • Hedefi sürükle'
                                  : 'ÖZEL ODA • Sanal hedef',
                            ),
                          ),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: mint,
                            foregroundColor: Colors.black,
                          ),
                          onPressed:
                              active && !s.loading && s.ammo > 0
                                  ? () => fire(hit)
                                  : null,
                          child: const Text('Etiketle'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!active)
                  Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(title),
                            if (game.error != null)
                              TextButton(
                                onPressed: () => game.send('ready'),
                                child: const Text('Tekrar bağlan'),
                              )
                            else if (s.phase == Phase.over &&
                                widget.onFinished != null)
                              TextButton(
                                onPressed: () => widget.onFinished!(s.result),
                                child: const Text('Sonucu göster'),
                              )
                            else if (game.paused ||
                                ((s.phase == Phase.wait ||
                                        s.phase == Phase.over) &&
                                    !s.ready))
                              TextButton(
                                onPressed: () => game.send('ready'),
                                child: Text(
                                  game.paused
                                      ? 'Devam et'
                                      : s.phase == Phase.over
                                      ? 'Rövanş'
                                      : 'Hazırım',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
