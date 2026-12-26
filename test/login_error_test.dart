import 'package:chat_application/chat_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/harness.dart';

void main() {
  setUp(setUpApp);

  testWidgets('a wrong password keeps you on the sign-in screen', (t) async {
    usePhone(t);
    await t.pumpWidget(const ChatApp());
    await waitFor(t, find.text('أهلاً من جديد'));
    await t.enterText(find.byType(TextField).at(1), 'demo@telework.app');
    await t.enterText(find.byType(TextField).at(2), 'wrongpass1');
    await t.pump();
    await t.tap(find.text('تسجيل الدخول'));
    await waitFor(t, find.text('البريد أو كلمة السر غير صحيحين'));
    expect(find.text('أهلاً من جديد'), findsOneWidget);
    await finish(t);
  });
}
