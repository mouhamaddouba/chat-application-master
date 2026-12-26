import 'package:chat_application/chat_app.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/harness.dart';

// One test per file: Hive keeps state for the whole isolate.
void main() {
  setUp(setUpApp);

  testWidgets('sign in, open a group, post, like and close', (t) async {
    usePhone(t);
    await t.pumpWidget(const ChatApp());
    await waitFor(t, find.text('أهلاً من جديد'));

    await t.tap(find.text('تعبئة'));
    await t.pump();
    await t.tap(find.text('تسجيل الدخول'));
    await waitFor(t, find.text('ليلى منصور'));
    expect(find.text('محادثاتك'), findsOneWidget);

    await t.tap(find.text('المجموعات'));
    await settle(t, rounds: 10);
    await waitFor(t, find.text('فريق تطبيق الجوال').hitTestable());
    await t.tap(find.text('فريق تطبيق الجوال'));
    final messages = getItInstance<FetchMessagesCubit>();
    await waitUntil(t, () => messages.state is FetchMessagesSuccessfully);
    final before = messages.messages.length;
    expect(before, greaterThan(3));

    // Post a discussion: the server echoes it back over the socket.
    await t.enterText(find.byType(TextField).last, 'تجربة من الاختبار');
    await t.pump();
    await t.tap(find.bySemanticsLabel('إرسال').last);
    await waitUntil(t, () => messages.messages.length == before + 1);
    expect(messages.messages.first.content, 'تجربة من الاختبار');
    await waitFor(t, find.text('تجربة من الاختبار'));

    // Like it.
    await t.tap(find.bySemanticsLabel('إعجاب').first);
    await waitUntil(t, () => messages.messages.first.likesList.contains('u_me'));

    // Close it.
    await t.tap(find.text('إغلاق').first);
    await waitUntil(t, () => messages.messages.first.status == 'close');
    await waitFor(t, find.text('إعادة فتح'));
    await finish(t);
  });
}
