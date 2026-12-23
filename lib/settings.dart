import 'package:flutter/material.dart';
import 'data.dart';
import 'frame.dart';

class SettingsPage extends StatefulWidget {
  final Options initial;
  const SettingsPage(this.initial, {super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool sound = widget.initial.sound, vibration = widget.initial.vibration;
  late int level = widget.initial.sensitivity;
  @override
  Widget build(BuildContext context) => Panel('Ayarlar', [
    SwitchListTile(
      title: const Text('Ses'),
      value: sound,
      onChanged: (v) => setState(() => sound = v),
    ),
    SwitchListTile(
      title: const Text('Titreşim'),
      value: vibration,
      onChanged: (v) => setState(() => vibration = v),
    ),
    Text('Hassasiyet   $level / 100'),
    Slider(
      value: level.toDouble(),
      max: 100,
      divisions: 100,
      onChanged: (v) => setState(() => level = v.round()),
    ),
    FilledButton(
      onPressed: () => Navigator.pop(context, Options(sound, vibration, level)),
      child: const Text('Kaydet'),
    ),
  ]);
}
