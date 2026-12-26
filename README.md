# TeleworkPro · chat_application

تطبيق نقاشات ومحادثات للعمل (مجموعات ومحادثات خاصة، ردود، إعجابات، فتح وإغلاق وأرشفة النقاش، مشاركة الملفات).

## التشغيل

- يحتاج Flutter 3.50 أو أحدث.
- `flutter pub get` ثم `flutter run`.
- افتراضياً التطبيق يشتغل مع خادم تجريبي داخل التطبيق (`USE_MOCK_API=true`)، وبيانات الدخول التجريبية:
  - البريد: `demo@telework.app`
  - كلمة السر: `12345678`

## الربط مع خادم حقيقي

```bash
flutter run --dart-define=USE_MOCK_API=false \
  --dart-define=API_BASE_URL=https://example.com/server/web/index.php \
  --dart-define=SOCKET_URL=wss://example.com/ws
```

بدون `API_BASE_URL` يستخدم التطبيق عنوان الخادم الأصلي للشركة.

## الخادم البديل (backend/)

خادم Dart مستقل بنفس المسارات وشكل البيانات وبروتوكول الـ WebSocket تبع الخادم الأصلي، ويشارك نفس محرك البيانات التجريبي الموجود بالتطبيق:

```bash
cd backend && dart pub get && dart run bin/server.dart --port 8080
flutter run --dart-define=USE_MOCK_API=false \
  --dart-define=API_BASE_URL=http://localhost:8080/server/web/index.php \
  --dart-define=SOCKET_URL=ws://localhost:8080/ws
```

## الاختبارات

```bash
flutter analyze
flutter test
flutter test --run-skipped --tags visual --update-goldens test/visual/tour_test.dart   # صور الشاشات
```
