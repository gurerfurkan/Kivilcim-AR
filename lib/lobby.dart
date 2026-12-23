import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'data.dart';
import 'frame.dart';

abstract class DuelService {
  String get label;
  Future<String> enter(String name, String? code);
  Future<Score?> ready(BuildContext context, String code, Options options);
  Future<void> leave(String code);
}

class Lobby extends StatefulWidget {
  final DuelService service;
  final Options options;
  final bool join;
  const Lobby(this.service, this.options, this.join, {super.key});
  @override
  State<Lobby> createState() => _LobbyState();
}

class _LobbyState extends State<Lobby> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), code = TextEditingController();
  String? room, error;
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    code.dispose();
    if (room != null) widget.service.leave(room!).catchError((Object _) {});
    super.dispose();
  }

  Future<void> next() async {
    if (busy) return;
    if (room == null && !form.currentState!.validate()) return;
    final service = widget.service;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (room == null) {
        final id = await service.enter(
          name.text.trim(),
          widget.join ? code.text.trim() : null,
        );
        if (!mounted) {
          await service.leave(id);
          return;
        }
        room = id;
      } else {
        final result = await service.ready(context, room!, widget.options);
        if (mounted && result != null) Navigator.pop(context, result);
      }
    } catch (_) {
      error = 'İşlem tamamlanamadı. Oda kodunu ve bağlantını kontrol et.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Panel(
    room != null
        ? 'Lobi'
        : widget.join
        ? 'Odaya katıl'
        : 'Oda kur',
    [
      Text(widget.service.label),
      if (room == null)
        Form(
          key: form,
          child: Column(
            children: [
              TextFormField(
                controller: name,
                enabled: !busy,
                validator: nickname,
                decoration: const InputDecoration(labelText: 'Takma ad'),
              ),
              if (widget.join)
                TextFormField(
                  controller: code,
                  enabled: !busy,
                  validator: roomCode,
                  keyboardType: TextInputType.text,
                  decoration: const InputDecoration(labelText: 'Oda kodu'),
                ),
            ],
          ),
        )
      else ...[
        SelectableText(
          'Oda  $room',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        TextButton(
          onPressed: () => Clipboard.setData(ClipboardData(text: room!)),
          child: const Text('Anahtarı kopyala'),
        ),
        Text('Oyuncu • ${name.text.trim()}'),
      ],
      if (error != null)
        Text(
          error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      if (busy) const LinearProgressIndicator(),
      FilledButton(
        onPressed: busy ? null : next,
        child: Text(
          room != null
              ? 'Oyuna geç'
              : widget.join
              ? 'Katıl'
              : 'Oluştur',
        ),
      ),
    ],
  );
}
