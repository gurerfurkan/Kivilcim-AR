import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'frame.dart';
import 'lobby.dart';
import 'results.dart';
import 'settings.dart';

class DuelHome extends StatefulWidget {
  final DuelService service;
  const DuelHome(this.service, {super.key});
  @override
  State<DuelHome> createState() => _Home();
}

class _Home extends State<DuelHome> {
  static const key = 'kivilcim.profile.v1';
  Profile profile = const Profile();
  bool loading = true, failed = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      profile = Profile.read(
        (await SharedPreferences.getInstance()).getString(key),
      );
      failed = false;
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> store(Profile value) async {
    setState(() {
      profile = value;
      loading = true;
    });
    try {
      if (!await (await SharedPreferences.getInstance()).setString(
        key,
        value.encode(),
      ))
        throw StateError('Kayıt');
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Değişiklikler yalnızca bu oturum için kaydedildi.'),
          ),
        );
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> play(bool join) async {
    while (mounted) {
      final result = await openPage<Score>(
        context,
        Lobby(widget.service, profile.options, join),
      );
      if (result == null || !mounted) return;
      await store(profile.add(result));
      if (!mounted) return;
      final again = await openPage<bool>(context, ResultPage(result));
      if (again != true) return;
    }
  }

  @override
  Widget build(BuildContext context) => Panel('Kıvılcım AR', [
    if (loading)
      const LinearProgressIndicator()
    else if (failed)
      OutlinedButton(
        onPressed: load,
        child: const Text('Kayıt okunamadı • Yeniden dene'),
      )
    else ...[
      Text(widget.service.label),
      MenuItem('Alıştırma', Icons.track_changes, () async {
        final result = await widget.service.ready(context, '', profile.options);
        if (!mounted || result == null) return;
        await store(profile.add(result));
        if (!mounted) return;
        await openPage<bool>(this.context, ResultPage(result, practice: true));
      }),
      FilledButton.icon(
        onPressed: () => play(false),
        icon: const Icon(Icons.add),
        label: const Text('Oda kur'),
      ),
      MenuItem('Odaya katıl', Icons.login, () => play(true)),
      MenuItem(
        'Maç geçmişi',
        Icons.history,
        () => openPage<void>(context, HistoryPage(profile.scores)),
      ),
      MenuItem('Ayarlar', Icons.tune, () async {
        final value = await openPage<Options>(
          context,
          SettingsPage(profile.options),
        );
        if (mounted && value != null)
          await store(Profile(value, profile.scores));
      }),
    ],
  ]);
}
