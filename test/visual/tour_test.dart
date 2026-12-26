// Renders the main screens to PNG files for review:
//   flutter test test/visual/tour_test.dart --update-goldens --tags visual
// The pictures land in test/visual/goldens/ (not committed).
@Tags(['visual'])
library;

import 'package:chat_application/chat_app.dart';
import 'package:chat_application/common/utilities/app_keys.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/presentation/cubits/appearance/appearance_cubit.dart';
import 'package:chat_application/presentation/cubits/languages/languages_cubit.dart';
import 'package:chat_application/domain/entities/language_entity.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

final _shot = GlobalKey();

Future<void> snap(WidgetTester t, String name) async {
  await expectLater(find.byKey(_shot), matchesGoldenFile('goldens/$name.png'));
}

Future<void> back(WidgetTester t) async {
  appNavigatorKey.currentState!.pop();
  await settle(t, rounds: 8);
}

void main() {
  setUp(setUpApp);

  testWidgets('tour', (t) async {
    await loadFonts();
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    usePhone(t);
    await t.pumpWidget(RepaintBoundary(key: _shot, child: const ChatApp()));

    // Splash, mid-way through drawing the mark.
    await t.pump(const Duration(milliseconds: 100));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 1150));
    await snap(t, '01_splash');

    await waitFor(t, find.text('أهلاً من جديد'));
    await settle(t, rounds: 8);
    await snap(t, '02_login');

    await t.tap(find.text('تعبئة'));
    await settle(t, rounds: 4);
    await snap(t, '03_login_filled');

    await t.tap(find.text('تسجيل الدخول'));
    await waitFor(t, find.text('ليلى منصور'));
    await settle(t, rounds: 14);
    await snap(t, '04_home_people');

    await t.tap(find.text('المجموعات'));
    await settle(t, rounds: 12);
    await snap(t, '05_home_groups');

    // Account sheet.
    await t.tap(find.byType(Hero).first);
    await settle(t, rounds: 8);
    await snap(t, '06_account_sheet');
    await t.tapAt(const Offset(200, 60));
    await settle(t, rounds: 8);

    // A group conversation.
    await t.tap(find.text('فريق تطبيق الجوال').hitTestable());
    await waitFor(t, find.textContaining('بدنا نثبّت موعد').hitTestable());
    await settle(t, rounds: 14);
    await snap(t, '07_conversation');

    // Reply inline on the newest discussion.
    await t.tap(find.text('3').hitTestable().first);
    await settle(t, rounds: 8);
    await snap(t, '08_inline_reply');
    await t.tap(find.text('3').hitTestable().first);
    await settle(t, rounds: 8);

    // Scroll up to older ones (image, closed).
    await t.drag(find.byType(ListView).first, const Offset(0, 520));
    await settle(t, rounds: 10);
    await snap(t, '09_conversation_older');

    // Discussion menu.
    await t.tap(find.byIcon(Icons.more_horiz_rounded).hitTestable().first);
    await settle(t, rounds: 8);
    await snap(t, '10_discussion_menu');
    await t.tapAt(const Offset(200, 80));
    await settle(t, rounds: 8);

    // Archive with countdown, on a closed discussion further up.
    await t.drag(find.byType(ListView).first, const Offset(0, 700));
    await settle(t, rounds: 10);
    final archiveIcons = find.byIcon(Icons.inventory_2_outlined).hitTestable();
    if (archiveIcons.evaluate().isNotEmpty) {
      await t.tap(archiveIcons.first);
      await settle(t, rounds: 10);
      await snap(t, '11_archive_countdown');
      await t.tap(find.text('تراجع'));
      await settle(t, rounds: 8);
    }

    // Back to newest and open all replies.
    await t.drag(find.byType(ListView).first, const Offset(0, -2000));
    await settle(t, rounds: 10);
    await t.tap(find.textContaining('عرض كل الردود').hitTestable().first);
    await settle(t, rounds: 14);
    await snap(t, '12_replies');
    await back(t);

    // Share sheet.
    await t.tap(find.byIcon(Icons.ios_share_rounded).hitTestable().first);
    await settle(t, rounds: 10);
    await snap(t, '13_share_sheet');
    await t.tapAt(const Offset(200, 60));
    await settle(t, rounds: 8);

    // Chat menu and archive list.
    await t.tap(find.byIcon(Icons.more_vert_rounded));
    await settle(t, rounds: 8);
    await snap(t, '14_chat_menu');
    await t.tap(find.text('النقاشات المؤرشفة'));
    await settle(t, rounds: 16);
    await snap(t, '15_archive');
    await back(t);

    // Type a new discussion.
    await t.enterText(find.byType(TextField).last, 'مين جاهز نراجع شاشة الإعدادات اليوم؟');
    await settle(t, rounds: 6);
    await snap(t, '16_composer');
    await t.tap(find.bySemanticsLabel('إرسال').last);
    await settle(t, rounds: 16);
    await snap(t, '17_posted');
    await back(t);

    // New group.
    await t.tap(find.byIcon(Icons.group_add_rounded));
    await settle(t, rounds: 14);
    await t.enterText(find.byType(TextField).first, 'فريق الإطلاق');
    FocusManager.instance.primaryFocus?.unfocus();
    await waitFor(t, find.text('سارة حمدان'));
    await t.ensureVisible(find.text('سارة حمدان'));
    await settle(t, rounds: 4);
    await t.tap(find.text('سارة حمدان').hitTestable());
    await settle(t, rounds: 4);
    await t.ensureVisible(find.text('عمر الشامي'));
    await t.tap(find.text('عمر الشامي').hitTestable());
    await settle(t, rounds: 4);
    await t.drag(find.byType(ListView).first, const Offset(0, 600));
    await settle(t, rounds: 10);
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(t, rounds: 6);
    await snap(t, '18_new_group');
    await t.tap(find.byIcon(Icons.close_rounded).first);
    await settle(t, rounds: 10);

    // A personal chat.
    await t.tap(find.text('الأفراد'));
    await settle(t, rounds: 10);
    await t.tap(find.text('سارة حمدان').hitTestable());
    await waitFor(t, find.textContaining('ألوان الحالات').hitTestable());
    await settle(t, rounds: 14);
    await snap(t, '19_personal_chat');
    await back(t);

    // Profile and settings.
    await t.tap(find.byType(Hero).first);
    await settle(t, rounds: 8);
    await t.tap(find.text('الملف الشخصي'));
    await settle(t, rounds: 14);
    await snap(t, '20_profile');
    await t.tap(find.text('الإعدادات').hitTestable());
    await settle(t, rounds: 14);
    await snap(t, '21_settings');
    await back(t);
    await back(t);

    // Dark mode.
    getItInstance<AppearanceCubit>().set(ThemeMode.dark);
    await settle(t, rounds: 12);
    await snap(t, '22_dark_home');
    await t.tap(find.text('المجموعات'));
    await settle(t, rounds: 10);
    await t.tap(find.text('فريق تطبيق الجوال').hitTestable());
    await settle(t, rounds: 20);
    await snap(t, '23_dark_conversation');
    await back(t);

    // English, left to right.
    getItInstance<AppearanceCubit>().set(ThemeMode.light);
    getItInstance<LanguageCubit>().toggleLanguage(LanguageEntity(code: 'en', value: 'English'));
    await settle(t, rounds: 20);
    await snap(t, '24_english_home');

    await finish(t);
  });
}
