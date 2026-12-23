import 'dart:io';

// Flutter şablonlarını geçici dizinde üretir. Mevcut ekranları değiştirmez.
Future<void> copyTree(Directory from, Directory to) async {
  await to.create(recursive: true);
  await for (final item in from.list(followLinks: false)) {
    final name = item.path.split(Platform.pathSeparator).last;
    if ([
      'local.properties',
      'Generated.xcconfig',
      'flutter_export_environment.sh',
      'ephemeral',
      '.gradle',
    ].contains(name))
      continue;
    final path = '${to.path}/$name';
    if (item is Directory) await copyTree(item, Directory(path));
    if (item is File) await item.copy(path);
  }
}

Future<void> main() async {
  if (!File('lib/main.dart').existsSync() ||
      !File('pubspec.yaml').existsSync()) {
    stderr.writeln('Komutu proje kökünden çalıştırın.');
    exitCode = 1;
    return;
  }
  final missing =
      ['android', 'ios'].where((p) => !Directory(p).existsSync()).toList();
  if (missing.isEmpty) {
    print('Platform klasörleri mevcut.');
    return;
  }
  final tmp = await Directory.systemTemp.createTemp('kivilcim_');
  try {
    final process = await Process.start(
      'flutter',
      [
        'create',
        '--no-pub',
        '--platforms',
        missing.join(','),
        '--org',
        'tr.kivilcim',
        '--project-name',
        'kivilcim_ar',
        tmp.path,
      ],
      runInShell: Platform.isWindows,
      mode: ProcessStartMode.inheritStdio,
    );
    if (await process.exitCode != 0) {
      exitCode = 1;
      return;
    }
    if (missing.contains('android')) {
      final file = File('${tmp.path}/android/app/src/main/AndroidManifest.xml');
      final xml = file.readAsStringSync();
      file.writeAsStringSync(
        xml.replaceFirst(
          '<application',
          '''<uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-feature android:name="android.hardware.camera" android:required="false"/>
    <application''',
        ),
      );
    }
    if (missing.contains('ios')) {
      final file = File('${tmp.path}/ios/Runner/Info.plist');
      file.writeAsStringSync(
        file.readAsStringSync().replaceFirst('<dict>', '''<dict>
    <key>NSCameraUsageDescription</key>
    <string>Oyun alanında arka kameranın canlı önizlemesini açar.</string>
    <key>NSMotionUsageDescription</key>
    <string>Telefonun dönüşüyle sanal hedefin konumunu ayarlar.</string>'''),
      );
    }
    for (final p in missing) {
      await copyTree(Directory('${tmp.path}/$p'), Directory(p));
    }
    print('Platformlar hazır. flutter pub get komutunu çalıştırın.');
  } finally {
    await tmp.delete(recursive: true);
  }
}
