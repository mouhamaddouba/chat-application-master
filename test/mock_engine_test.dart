import 'dart:convert';

import 'package:chat_application/data/mock/mock_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockEngine engine;

  String login(String email) {
    final r = engine.handleHttp(
      method: 'POST',
      path: '/users/login',
      body: jsonEncode({'email': email, 'password': MockEngine.password}),
    );
    return r.body['access_token'] as String;
  }

  Map<String, dynamic> get(String token, String path, [Map<String, String> q = const {}]) =>
      engine.handleHttp(method: 'GET', path: path, query: q, authorization: 'Bearer $token').body;

  setUp(() => engine = MockEngine(lively: false));

  test('login works with the demo account and refuses a wrong password', () {
    final ok = engine.handleHttp(
      method: 'POST',
      path: '/users/login',
      body: jsonEncode({'email': 'demo@telework.app', 'password': '12345678'}),
    );
    expect(ok.body['status'], 'ok');
    expect(ok.body['user']['nameDetails']['familyNameKanji'], 'يوسف');
    final bad = engine.handleHttp(
      method: 'POST',
      path: '/users/login',
      body: jsonEncode({'email': 'demo@telework.app', 'password': 'nope'}),
    );
    expect(bad.body['status'], isNot('ok'));
  });

  test('routes need a token', () {
    final r = engine.handleHttp(method: 'GET', path: '/chat/api/get_user_chats');
    expect(r.status, 401);
  });

  test('chats come back in the original shape', () {
    final token = login('demo@telework.app');
    final chats = get(token, '/chat/api/get_user_chats');
    expect(chats['status'], 'ok');
    final groups = chats['groupChats'] as List;
    final personals = chats['personalChats'] as List;
    expect(groups, isNotEmpty);
    expect(personals, isNotEmpty);
    final p = personals.first as Map;
    expect(p['type'], 'personal');
    expect(p['userData']['_id'], isNotNull);
    expect((p['membersIds'] as List).length, 2);
    final mobile = groups.firstWhere((g) => g['_id'] == 'g_mobile') as Map;
    expect(mobile['newNotifications'], 2);
  });

  test('old messages are newest first and skip archived ones', () {
    final token = login('demo@telework.app');
    final page = get(token, '/chat/api/get_old_messages', {'chatId': 'g_mobile', 'offset': '0', 'limit': '20'});
    final list = (page['messages'] as List).cast<Map>();
    expect(list.every((m) => m['status'] != 'archive'), isTrue);
    final dates = list.map((m) => DateTime.parse(m['createdDate'] as String)).toList();
    for (var i = 1; i < dates.length; i++) {
      expect(dates[i - 1].isAfter(dates[i]) || dates[i - 1] == dates[i], isTrue);
    }
    final archived = get(token, '/chat/api/get_archived_messages', {'chatId': 'g_mobile', 'offset': '0', 'limit': '20'});
    expect((archived['messages'] as List), hasLength(2));
  });

  group('socket', () {
    late List<Map<String, dynamic>> me;
    late List<Map<String, dynamic>> layla;

    void send(String conn, String action, Map<String, dynamic> data) =>
        engine.receive(conn, jsonEncode({'action': action, 'data': data}));

    setUp(() {
      me = [];
      layla = [];
      engine.connect('a', (f) => me.add(jsonDecode(f) as Map<String, dynamic>));
      engine.connect('b', (f) => layla.add(jsonDecode(f) as Map<String, dynamic>));
      send('a', 'newConnection', {'user': {'_id': 'u_me', 'name': 'يوسف'}});
      send('b', 'newConnection', {'user': {'_id': 'u_layla', 'name': 'ليلى'}});
      me.clear();
      layla.clear();
    });

    test('a new discussion reaches every member, the sender too', () {
      send('a', 'newDiscussion', {
        'chat': {'_id': 'p_layla', 'type': 'personal'},
        'newDiscussion': {
          'sender': {'_id': 'u_me', 'name': 'يوسف'},
          'content': 'سطر "فيه" اقتباس\nوسطر ثاني',
          'contentType': 'text',
        },
      });
      expect(me.single['type'], 'newDiscussion');
      final got = layla.single['data']['newDiscussion'] as Map;
      expect(got['content'], 'سطر "فيه" اقتباس\nوسطر ثاني');
      expect(got['chatId'], 'p_layla');
      expect(got['_id'], isNotNull);
      final token = login('layla@telework.app');
      final chats = get(token, '/chat/api/get_user_chats');
      final p = (chats['personalChats'] as List).firstWhere((c) => c['_id'] == 'p_layla');
      expect(p['newNotifications'], 1);
    });

    test('likes go to others only and never double', () {
      final token = login('demo@telework.app');
      final first = (get(token, '/chat/api/get_old_messages', {'chatId': 'p_layla', 'offset': '0', 'limit': '1'})['messages'] as List).first as Map;
      for (var i = 0; i < 2; i++) {
        send('a', 'likeDiscussion', {'discussionId': first['_id'], 'userId': 'u_me', 'type': 'like'});
      }
      expect(me, isEmpty);
      expect(layla.where((e) => e['type'] == 'likeDiscussion'), hasLength(2));
      final again = (get(token, '/chat/api/get_old_messages', {'chatId': 'p_layla', 'offset': '0', 'limit': '1'})['messages'] as List).first as Map;
      expect((again['likes'] as List).where((l) => l == 'u_me'), hasLength(1));
    });

    test('replies, status and edits', () {
      final token = login('demo@telework.app');
      final d = (get(token, '/chat/api/get_old_messages', {'chatId': 'p_layla', 'offset': '0', 'limit': '1'})['messages'] as List).first as Map;
      send('a', 'newReply', {
        'discussionId': d['_id'],
        'newReply': {'sender': {'_id': 'u_me'}, 'content': 'تمام'},
      });
      expect(me.last['type'], 'newReply');
      expect(layla.last['data']['newReply']['content'], 'تمام');

      send('a', 'changeMessageStatus', {'discussionId': d['_id'], 'status': 'close'});
      expect(layla.last['data']['status'], 'close');

      // Only the author may edit: this one was written by Layla.
      final before = layla.length;
      send('a', 'editDiscussion', {'discussion': {'_id': d['_id'], 'content': 'x'}});
      expect(layla.length, before);
    });

    test('creating a group and uploading a file', () {
      final token = login('demo@telework.app');
      final g = engine.handleHttp(
        method: 'POST',
        path: '/chat/api/create_group',
        authorization: 'Bearer $token',
        body: jsonEncode({'name': 'فريق جديد', 'description': '', 'membersIds': ['u_sara'], 'logo': null}),
      ).body;
      expect(g['status'], 'ok');
      expect(g['group']['membersIds'], containsAll(['u_me', 'u_sara']));
      final f = engine.handleHttp(
        method: 'POST',
        path: '/chat/api/upload_file',
        authorization: 'Bearer $token',
        fields: {'name': 'plan.pdf'},
        uploadSize: 2048,
      ).body;
      expect(f['file']['ext'], 'pdf');
      expect(f['file']['size'], '2048');
    });
  });
}
