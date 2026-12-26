import 'dart:io';

import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:logger/logger.dart';

/// Fresh storage and a fresh, quiet demo server for every test.
Future<void> setUpApp() async {
  isTestMode = true;
  Logger.level = Level.off;
  final dir = Directory.systemTemp.createTempSync('telework_test');
  Hive.init(dir.path);
  registerTableAdapters();
  await GetIt.I.reset();
  await init();
}

bool _fontsLoaded = false;

/// Real fonts, so screenshots look like the app.
Future<void> loadFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  Future<void> family(String name, List<String> files) async {
    final loader = FontLoader(name);
    for (final f in files) {
      final bytes = File(f).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await family('IBMPlexSansArabic', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/IBMPlexSansArabic-$w.ttf',
  ]);
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '/tmp/flutter_sdk/flutter';
  final icons = File('$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) await family('MaterialIcons', [icons.path]);
  // Japanese, only if a copy was put there for screenshots.
  final jp = File(Platform.environment['TEST_JP_FONT'] ?? '/tmp/testfonts/NotoSansJP.ttf');
  if (jp.existsSync()) await family('NotoSansJP', [jp.path]);
  const emoji = '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf';
  if (File(emoji).existsSync()) await family('NotoColorEmoji', [emoji]);
}

/// Lets real I/O (Hive) and fake-clock work (animations, demo latency) both
/// move forward.
Future<void> settle(WidgetTester t, {int rounds = 10, int ms = 120}) async {
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(Duration(milliseconds: ms));
  }
}

void usePhone(WidgetTester t, {Size size = const Size(390, 844), double ratio = 2}) {
  t.view.physicalSize = size * ratio;
  t.view.devicePixelRatio = ratio;
  addTearDown(t.view.reset);
}

/// Pumps until [finder] finds something (real I/O can be slow).
Future<void> waitFor(WidgetTester t, Finder finder, {int maxRounds = 200}) async {
  for (var i = 0; i < maxRounds; i++) {
    if (finder.evaluate().isNotEmpty) {
      await settle(t, rounds: 3);
      return;
    }
    await settle(t, rounds: 1);
  }
  throw TestFailure('Timed out waiting for $finder');
}

/// Pumps until [test] is true.
Future<void> waitUntil(WidgetTester t, bool Function() test, {int maxRounds = 200}) async {
  for (var i = 0; i < maxRounds; i++) {
    if (test()) {
      await settle(t, rounds: 3);
      return;
    }
    await settle(t, rounds: 1);
  }
  throw TestFailure('Timed out waiting for a condition');
}

/// Removes the app and lets any short timers run out.
Future<void> finish(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 10));
}
