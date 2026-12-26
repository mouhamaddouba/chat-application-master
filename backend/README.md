# TeleworkPro stand-in server

A small server that speaks the same protocol as the original TeleworkPro
server (REST under `/server/web/index.php` and a WebSocket at `/ws`), with
demo colleagues, groups and discussions. It runs the same engine as the app's
built-in demo mode (`lib/data/mock/mock_engine.dart`).

```bash
cd backend
dart run bin/server.dart --port 8080      # add --quiet to stop demo activity
```

Run the app against it (Android emulator address shown):

```bash
flutter run --dart-define=USE_MOCK_API=false \
  --dart-define=API_BASE_URL=http://10.0.2.2:8080/server/web/index.php \
  --dart-define=SOCKET_URL=ws://10.0.2.2:8080/ws
```

Demo login: `demo@telework.app` / `12345678`. Every colleague can log in too
(`layla@`, `karim@`, `sara@`, `omar@`, `rana@`, `tarek@`, `hiba@`, `majed@`,
`nour@` … `telework.app`, same password), so two devices can talk live.

| Route | Method |
|---|---|
| `/users/login` | POST `{email, password}` |
| `/chat/api/get_user_chats` | GET |
| `/chat/api/get_old_messages?chatId&offset&limit` | GET |
| `/chat/api/get_archived_messages?chatId&offset&limit` | GET |
| `/chat/api/create_group` | POST `{name, description, membersIds, logo}` |
| `/chat/api/upload_file` | POST multipart (`file`, `name`, `tmp_name`) |

Socket actions: `newConnection`, `newDiscussion`, `newReply`,
`likeDiscussion`, `changeMessageStatus`, `editDiscussion`,
`shareDiscussion`, `updateGroup`, `removeNewNotifications`,
`getOfflineEvents`.
