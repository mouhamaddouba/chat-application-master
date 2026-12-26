// The demo server, written in plain Dart (only dart: imports) so that the
// app (in-app demo mode) and the standalone server in `backend/` run exactly
// the same code.
//
// It speaks the same protocol as the original TeleworkPro server:
// * REST under the base url: /users/login, /chat/api/get_user_chats,
//   /chat/api/get_old_messages, /chat/api/get_archived_messages,
//   /chat/api/create_group, /chat/api/upload_file
// * WebSocket frames: the client sends {"action": ..., "data": {...}} and the
//   server answers {"type": ..., ...}.

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'mock_seed.dart';

/// A response for one REST call.
class MockHttpResponse {
  const MockHttpResponse(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;

  String get json => jsonEncode(body);
}

/// An uploaded file as the demo server keeps it.
class MockUpload {
  MockUpload(this.id, this.name, this.size, this.url);
  final String id;
  final String name;
  final int size;
  final String url;
}

typedef MockSender = void Function(String frame);
typedef MockScheduler = void Function(Duration delay, void Function() run);

class _User {
  _User(this.id, this.first, this.last, this.email, this.role, this.roleEn,
      this.employeeNumber);
  final String id;
  final String first;
  final String last;
  final String email;
  final String role;
  final String roleEn;
  final int employeeNumber;
  String image = '';
  DateTime lastSeen = DateTime.now().toUtc();
  String get name => '$first $last';

  Map<String, dynamic> get sender => {'_id': id, 'name': first, 'img': image};
}

class _Reply {
  _Reply(this.id, this.sender, this.content, this.createdAt,
      {this.contentType = 'text', this.file});
  final String id;
  final Map<String, dynamic> sender;
  final String content;
  final DateTime createdAt;
  final String contentType;
  final Map<String, dynamic>? file;
  final List<String> likes = [];

  Map<String, dynamic> toJson() => {
        '_id': id,
        'sender': sender,
        'content': content,
        'contentType': contentType,
        'file': file,
        'likes': likes,
        'createdDate': MockEngine.formatDate(createdAt),
      };
}

class _Discussion {
  _Discussion(this.id, this.chatId, this.sender, this.content, this.createdAt,
      {this.contentType = 'text', this.file, this.status = 'open'});
  final String id;
  final String chatId;
  final Map<String, dynamic> sender;
  String content;
  final DateTime createdAt;
  final String contentType;
  final Map<String, dynamic>? file;
  String status;
  final List<String> likes = [];
  final List<_Reply> replies = [];

  DateTime get lastActivity =>
      replies.isEmpty ? createdAt : replies.last.createdAt;

  Map<String, dynamic> toJson() => {
        '_id': id,
        'chatId': chatId,
        'sender': sender,
        'content': content,
        'contentType': contentType,
        'file': file,
        'replies': replies.map((r) => r.toJson()).toList(),
        'likes': likes,
        'status': status,
        'createdDate': MockEngine.formatDate(createdAt),
      };
}

class _Chat {
  _Chat(this.id, this.type, this.name, this.description, this.members,
      this.createdAt,
      {this.logo = ''});
  final String id;
  final String type; // group | personal
  String name;
  String description;
  List<String> members;
  String logo;
  final DateTime createdAt;
  final List<_Discussion> discussions = [];

  bool get isGroup => type == 'group';

  DateTime get lastActivity {
    var last = createdAt;
    for (final d in discussions) {
      if (d.createdAt.isAfter(last)) last = d.createdAt;
    }
    return last;
  }
}

class _Connection {
  _Connection(this.id, this.send);
  final String id;
  final MockSender send;
  String? userId;
}

/// The whole demo server: users, chats, discussions and live events.
class MockEngine {
  MockEngine({
    DateTime Function()? clock,
    this.lively = true,
    Random? random,
    MockScheduler? scheduler,
    String Function(String id, String name)? fileUrl,
  })  : _clock = clock ?? (() => DateTime.now().toUtc()),
        _random = random ?? Random(7),
        _scheduler = scheduler ?? _defaultScheduler,
        _fileUrl = fileUrl ?? ((id, name) => 'mock-file://$id/$name') {
    _seed();
  }

  static void _defaultScheduler(Duration delay, void Function() run) =>
      Timer(delay, run);

  static const String password = '12345678';

  final DateTime Function() _clock;
  final Random _random;
  final MockScheduler _scheduler;
  final String Function(String id, String name) _fileUrl;

  /// When true the demo colleagues reply, like and post on their own.
  bool lively;

  final Map<String, _User> _users = {};
  final Map<String, _Chat> _chats = {};
  final Map<String, String> _tokens = {}; // token -> user id
  final Map<String, Map<String, int>> _unread = {}; // user -> chat -> count
  final Map<String, _Connection> _connections = {};
  final Set<String> _online = {};
  final Map<String, MockUpload> uploads = {};
  int _seq = 1000;
  int _spontaneous = 0;
  bool _presenceStarted = false;

  DateTime get now => _clock();

  String _id(String prefix) => '$prefix${(++_seq).toRadixString(36)}';

  static String formatDate(DateTime d) {
    final u = d.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${u.year}-${two(u.month)}-${two(u.day)}T${two(u.hour)}:'
        '${two(u.minute)}:${two(u.second)}Z';
  }

  // ---------------------------------------------------------------- seed --

  void _seed() {
    for (final u in MockSeed.users) {
      _users[u.id] = _User(u.id, u.first, u.last, u.email, u.role, u.roleEn,
          u.employeeNumber);
    }
    final t = now;
    for (final c in MockSeed.chats) {
      final chat = _Chat(c.id, c.isGroup ? 'group' : 'personal', c.name,
          c.description, List.of(c.members),
          t.subtract(const Duration(days: 40)));
      for (final d in c.discussions) {
        final author = _users[d.author]!;
        final disc = _Discussion(
          _id('d'),
          chat.id,
          author.sender,
          d.content,
          t.subtract(Duration(minutes: d.minutesAgo)),
          contentType: d.file == null
              ? 'text'
              : (d.file!.isImage ? 'image' : 'file'),
          file: d.file == null
              ? null
              : {
                  'name': d.file!.name,
                  'url': d.file!.url,
                  'size': d.file!.size,
                  'ext': d.file!.ext,
                },
          status: d.status,
        );
        disc.likes.addAll(d.likes);
        for (final r in d.replies) {
          disc.replies.add(_Reply(_id('r'), _users[r.author]!.sender,
              r.content, t.subtract(Duration(minutes: r.minutesAgo))));
        }
        chat.discussions.add(disc);
      }
      chat.discussions.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      _chats[chat.id] = chat;
      for (final entry in c.unread.entries) {
        _unread.putIfAbsent(entry.key, () => {})[chat.id] = entry.value;
      }
    }
    // A few colleagues are "online" from the start.
    _online.addAll(MockSeed.initiallyOnline);
  }

  _User? userForToken(String? token) {
    if (token == null) return null;
    final clean = token.replaceFirst('Bearer ', '').trim();
    final id = _tokens[clean];
    return id == null ? null : _users[id];
  }

  // ---------------------------------------------------------------- REST --

  /// Handles one REST call. [path] is the part after the base url, for
  /// example `/chat/api/get_user_chats`.
  MockHttpResponse handleHttp({
    required String method,
    required String path,
    Map<String, String> query = const {},
    String? authorization,
    String? body,
    Map<String, String> fields = const {},
    String? uploadName,
    int uploadSize = 0,
    String? uploadId,
  }) {
    final route = path.endsWith('/') ? path.substring(0, path.length - 1) : path;
    try {
      if (route == '/users/login' && method == 'POST') {
        return _login(_jsonBody(body));
      }
      final user = userForToken(authorization);
      if (user == null) {
        return const MockHttpResponse(401, {'status': 'error', 'message': 'Unauthorized'});
      }
      switch (route) {
        case '/chat/api/get_user_chats':
          return MockHttpResponse(200, _userChats(user));
        case '/chat/api/get_old_messages':
          return MockHttpResponse(200, _messages(user, query, archived: false));
        case '/chat/api/get_archived_messages':
          return MockHttpResponse(200, _messages(user, query, archived: true));
        case '/chat/api/create_group':
          return MockHttpResponse(200, _createGroup(user, _jsonBody(body)));
        case '/chat/api/upload_file':
          return MockHttpResponse(
              200,
              _upload(fields['name'] ?? uploadName ?? 'file', uploadSize,
                  uploadId: uploadId));
      }
      return const MockHttpResponse(404, {'status': 'error', 'message': 'Not found'});
    } catch (e) {
      return MockHttpResponse(500, {'status': 'error', 'message': '$e'});
    }
  }

  Map<String, dynamic> _jsonBody(String? body) {
    if (body == null || body.isEmpty) return {};
    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : {};
  }

  MockHttpResponse _login(Map<String, dynamic> body) {
    final email = '${body['email'] ?? ''}'.trim().toLowerCase();
    final pass = '${body['password'] ?? ''}';
    final user = _users.values.where((u) => u.email == email).firstOrNull;
    if (user == null || pass != password) {
      return const MockHttpResponse(200, {'status': 'error', 'message': 'Wrong email or password'});
    }
    final token = 'tk_${user.id}_${(++_seq).toRadixString(36)}';
    _tokens[token] = user.id;
    return MockHttpResponse(200, {
      'status': 'ok',
      'access_token': token,
      'user': {
        '_id': user.id,
        'nameDetails': {
          'familyNameKanji': user.first,
          'nameKanji': user.last,
          'familyNameKatakana': user.first,
          'nameKatakana': user.last,
        },
        'email': user.email,
        'employeeNumber': user.employeeNumber,
        'role': [
          {'nameEn': user.roleEn, 'name': user.role}
        ],
        'isDelete': '0',
        'isActive': true,
        'creationDate': formatDate(now.subtract(const Duration(days: 400))),
        'onlineStatus': true,
        'workingStatus': true,
        'image': user.image,
      },
    });
  }

  int _unreadFor(String userId, String chatId) =>
      _unread[userId]?[chatId] ?? 0;

  Map<String, dynamic> chatJson(_Chat chat, String forUserId,
      {bool withLastMessage = true}) {
    final visible =
        chat.discussions.where((d) => d.status != 'archive').toList();
    final last = withLastMessage && visible.isNotEmpty ? [visible.last.toJson()] : [];
    if (chat.isGroup) {
      return {
        '_id': chat.id,
        'type': 'group',
        'name': chat.name,
        'description': chat.description,
        'membersIds': chat.members,
        'logo': chat.logo,
        'createdDate': formatDate(chat.createdAt),
        'lastUpdate': chat.lastActivity.millisecondsSinceEpoch ~/ 1000,
        'newNotifications': _unreadFor(forUserId, chat.id),
        'messages': last,
      };
    }
    final otherId =
        chat.members.firstWhere((m) => m != forUserId, orElse: () => forUserId);
    final other = _users[otherId]!;
    return {
      '_id': chat.id,
      'type': 'personal',
      'name': other.name,
      'description': other.role,
      'membersIds': chat.members,
      'logo': other.image,
      'createdDate': formatDate(chat.createdAt),
      'userData': {
        '_id': other.id,
        'name': other.name,
        'status': _online.contains(other.id),
        'workingStatus': true,
        'lastSeen': formatDate(other.lastSeen),
      },
      'newNotifications': _unreadFor(forUserId, chat.id),
      'messages': last,
    };
  }

  Map<String, dynamic> _userChats(_User user) {
    final mine = _chats.values.where((c) => c.members.contains(user.id)).toList()
      ..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
    return {
      'status': 'ok',
      'groupChats': [
        for (final c in mine.where((c) => c.isGroup)) chatJson(c, user.id)
      ],
      'personalChats': [
        for (final c in mine.where((c) => !c.isGroup)) chatJson(c, user.id)
      ],
    };
  }

  Map<String, dynamic> _messages(_User user, Map<String, String> query,
      {required bool archived}) {
    final chat = _chats[query['chatId']];
    if (chat == null || !chat.members.contains(user.id)) {
      return {'status': 'ok', 'messages': []};
    }
    final offset = int.tryParse(query['offset'] ?? '') ?? 0;
    final limit = int.tryParse(query['limit'] ?? '') ?? 20;
    final list = chat.discussions
        .where((d) => archived ? d.status == 'archive' : d.status != 'archive')
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final page = list.skip(offset).take(limit).map((d) => d.toJson()).toList();
    return {'status': 'ok', 'messages': page};
  }

  Map<String, dynamic> _createGroup(_User user, Map<String, dynamic> body) {
    final name = '${body['name'] ?? ''}'.trim();
    if (name.isEmpty) return {'status': 'error', 'message': 'Name is required'};
    final members = <String>{
      user.id,
      ...((body['membersIds'] as List?) ?? const []).map((e) => '$e'),
    }.where(_users.containsKey).toList();
    final logo = body['logo'];
    final chat = _Chat(_id('g'), 'group', name, '${body['description'] ?? ''}',
        members, now,
        logo: logo is String ? logo : '');
    _chats[chat.id] = chat;
    return {'status': 'ok', 'group': chatJson(chat, user.id)};
  }

  Map<String, dynamic> _upload(String name, int size, {String? uploadId}) {
    final id = uploadId ?? _id('f');
    final dot = name.lastIndexOf('.');
    final ext = dot == -1 ? '' : name.substring(dot + 1).toLowerCase();
    final url = _fileUrl(id, name);
    uploads[id] = MockUpload(id, name, size, url);
    return {
      'status': 'ok',
      'file': {'name': name, 'url': url, 'size': '$size', 'ext': ext},
    };
  }

  // -------------------------------------------------------------- socket --

  /// A new socket connection. Nothing is known about the user until it sends
  /// `newConnection`.
  void connect(String connectionId, MockSender send) {
    _connections[connectionId] = _Connection(connectionId, send);
  }

  void disconnect(String connectionId) {
    final conn = _connections.remove(connectionId);
    final userId = conn?.userId;
    if (userId == null) return;
    final stillHere = _connections.values.any((c) => c.userId == userId);
    if (!stillHere && !MockSeed.initiallyOnline.contains(userId)) {
      _online.remove(userId);
      _users[userId]?.lastSeen = now;
      _broadcastAll({'type': 'userOffline', 'userId': userId});
    }
  }

  /// One frame from a client.
  void receive(String connectionId, String frame) {
    final conn = _connections[connectionId];
    if (conn == null) return;
    Map<String, dynamic> message;
    try {
      message = jsonDecode(frame) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final action = '${message['action']}';
    final data = message['data'] is Map<String, dynamic>
        ? message['data'] as Map<String, dynamic>
        : <String, dynamic>{};
    switch (action) {
      case 'newConnection':
        _onNewConnection(conn, data);
      case 'newDiscussion':
        _onNewDiscussion(conn, data);
      case 'shareDiscussion':
        _onNewDiscussion(conn, data, shared: true);
      case 'newReply':
        _onNewReply(conn, data);
      case 'likeDiscussion':
        _onLike(conn, data);
      case 'changeMessageStatus':
        _onStatus(conn, data);
      case 'editDiscussion':
        _onEdit(conn, data);
      case 'updateGroup':
        _onUpdateGroup(conn, data);
      case 'removeNewNotifications':
        final userId = conn.userId;
        final chatId = '${data['chatId']}';
        if (userId != null) _unread.putIfAbsent(userId, () => {})[chatId] = 0;
      case 'getOfflineEvents':
        break; // the demo server keeps no offline queue
    }
  }

  void _send(_Connection conn, Map<String, dynamic> event) =>
      conn.send(jsonEncode(event));

  void _broadcastAll(Map<String, dynamic> event) {
    final frame = jsonEncode(event);
    for (final c in _connections.values) {
      if (c.userId != null) c.send(frame);
    }
  }

  void _broadcastToChat(_Chat chat, Map<String, dynamic> Function(String userId) build,
      {String? exceptUser}) {
    for (final c in _connections.values) {
      final uid = c.userId;
      if (uid == null || uid == exceptUser || !chat.members.contains(uid)) continue;
      c.send(jsonEncode(build(uid)));
    }
  }

  void _onNewConnection(_Connection conn, Map<String, dynamic> data) {
    final user = data['user'];
    final id = user is Map ? '${user['_id']}' : '';
    final u = _users[id];
    if (u == null) return;
    conn.userId = id;
    _online.add(id);
    _broadcastAll({
      'type': 'newConnection',
      'user': {'_id': id, 'name': u.name},
    });
    for (final other in _online) {
      if (other == id) continue;
      _send(conn, {
        'type': 'newConnection',
        'user': {'_id': other, 'name': _users[other]?.name},
      });
    }
    _startPresence();
  }

  _Discussion _addDiscussion(_Chat chat, Map<String, dynamic> sender,
      String content, String contentType, Map<String, dynamic>? file) {
    final disc = _Discussion(_id('d'), chat.id, sender, content, now,
        contentType: contentType, file: file);
    chat.discussions.add(disc);
    return disc;
  }

  void _publishDiscussion(_Chat chat, _Discussion disc) {
    final senderId = '${disc.sender['_id']}';
    for (final m in chat.members) {
      if (m == senderId) continue;
      final map = _unread.putIfAbsent(m, () => {});
      map[chat.id] = (map[chat.id] ?? 0) + 1;
    }
    _broadcastToChat(
      chat,
      (uid) => {
        'type': 'newDiscussion',
        'data': {
          'chat': chatJson(chat, uid, withLastMessage: false),
          'newDiscussion': disc.toJson(),
        },
      },
    );
  }

  void _onNewDiscussion(_Connection conn, Map<String, dynamic> data,
      {bool shared = false}) {
    final chat = _chats[_chatIdOf(data)];
    final userId = conn.userId;
    if (chat == null || userId == null || !chat.members.contains(userId)) return;
    final raw = data['newDiscussion'] is Map ? data['newDiscussion'] as Map : {};
    final me = _users[userId]!;
    final file = raw['file'] is Map && (raw['file'] as Map)['url'] != null
        ? Map<String, dynamic>.from(raw['file'] as Map)
        : null;
    final contentType = file == null ? 'text' : '${raw['contentType'] ?? 'file'}';
    final disc = _addDiscussion(chat, me.sender, '${raw['content'] ?? ''}',
        contentType == 'text' && file != null ? 'file' : contentType, file);
    _publishDiscussion(chat, disc);
    if (lively) _reactToDiscussion(chat, disc, userId);
  }

  String? _chatIdOf(Map<String, dynamic> data) {
    final chat = data['chat'];
    if (chat is Map) return '${chat['_id']}';
    return data['chatId'] == null ? null : '${data['chatId']}';
  }

  _Discussion? _findDiscussion(String? id) {
    if (id == null) return null;
    for (final chat in _chats.values) {
      for (final d in chat.discussions) {
        if (d.id == id) return d;
      }
    }
    return null;
  }

  void _onNewReply(_Connection conn, Map<String, dynamic> data) {
    final userId = conn.userId;
    final disc = _findDiscussion('${data['discussionId']}');
    if (userId == null || disc == null) return;
    final raw = data['newReply'] is Map ? data['newReply'] as Map : {};
    final file = raw['file'] is Map && (raw['file'] as Map)['url'] != null
        ? Map<String, dynamic>.from(raw['file'] as Map)
        : null;
    final reply = _addReply(disc, _users[userId]!, '${raw['content'] ?? ''}',
        contentType: file == null ? 'text' : '${raw['contentType'] ?? 'file'}',
        file: file);
    if (reply != null && lively) _reactToReply(disc, userId);
  }

  _Reply? _addReply(_Discussion disc, _User author, String content,
      {String contentType = 'text', Map<String, dynamic>? file}) {
    final chat = _chats[disc.chatId];
    if (chat == null) return null;
    final reply = _Reply(_id('r'), {
      '_id': author.id,
      'name': author.name,
      'img': author.image,
    }, content, now, contentType: contentType, file: file);
    disc.replies.add(reply);
    _broadcastToChat(
      chat,
      (_) => {
        'type': 'newReply',
        'data': {
          'chat': {'_id': chat.id, 'type': chat.type},
          'discussionId': disc.id,
          'newReply': reply.toJson(),
        },
      },
    );
    return reply;
  }

  void _onLike(_Connection conn, Map<String, dynamic> data) {
    final userId = conn.userId;
    final disc = _findDiscussion('${data['discussionId']}');
    if (userId == null || disc == null) return;
    _like(disc, userId, like: '${data['type']}' != 'dislike');
  }

  void _like(_Discussion disc, String userId, {required bool like}) {
    final chat = _chats[disc.chatId];
    if (chat == null) return;
    if (like) {
      if (!disc.likes.contains(userId)) disc.likes.add(userId);
    } else {
      disc.likes.remove(userId);
    }
    _broadcastToChat(
      chat,
      (_) => {
        'type': 'likeDiscussion',
        'data': {
          'discussionId': disc.id,
          'userId': userId,
          'type': like ? 'like' : 'dislike',
        },
      },
      exceptUser: userId,
    );
  }

  void _onStatus(_Connection conn, Map<String, dynamic> data) {
    final userId = conn.userId;
    final disc = _findDiscussion('${data['discussionId']}');
    final status = '${data['status']}';
    if (userId == null || disc == null) return;
    if (!const {'open', 'close', 'archive'}.contains(status)) return;
    disc.status = status;
    final chat = _chats[disc.chatId]!;
    _broadcastToChat(
      chat,
      (_) => {
        'type': 'changeMessageStatus',
        'data': {'discussionId': disc.id, 'status': status},
      },
      exceptUser: userId,
    );
  }

  void _onEdit(_Connection conn, Map<String, dynamic> data) {
    final userId = conn.userId;
    final raw = data['discussion'] is Map ? data['discussion'] as Map : {};
    final disc = _findDiscussion('${raw['_id']}');
    if (userId == null || disc == null) return;
    if ('${disc.sender['_id']}' != userId) return; // only the author edits
    disc.content = '${raw['content'] ?? disc.content}';
    final chat = _chats[disc.chatId]!;
    _broadcastToChat(
      chat,
      (_) => {
        'type': 'editDiscussion',
        'data': {
          'discussion': {'_id': disc.id, 'content': disc.content},
        },
      },
      exceptUser: userId,
    );
  }

  void _onUpdateGroup(_Connection conn, Map<String, dynamic> data) {
    final userId = conn.userId;
    final chat = _chats[_chatIdOf(data)];
    if (userId == null || chat == null || !chat.isGroup) return;
    final raw = data['chat'] is Map ? data['chat'] as Map : {};
    final everyone = {...chat.members};
    final members = ((data['oldAndNewMembers'] as List?) ?? const [])
        .map((e) => '$e')
        .where(_users.containsKey)
        .toSet();
    if (members.isNotEmpty) chat.members = members.toList();
    if ('${raw['name'] ?? ''}'.trim().isNotEmpty) chat.name = '${raw['name']}';
    if (raw['description'] != null) chat.description = '${raw['description']}';
    final logo = data['logo'];
    if (logo is String && logo.isNotEmpty) chat.logo = logo;
    everyone.addAll(chat.members);
    final event = {
      'type': 'updateGroup',
      'data': {
        'chat': chatJson(chat, userId),
        'oldAndNewMembers': chat.members,
        'logo': chat.logo,
      },
    };
    for (final c in _connections.values) {
      if (c.userId != null && everyone.contains(c.userId)) _send(c, event);
    }
  }

  // -------------------------------------------------------- lively demo --

  T _pick<T>(List<T> list) => list[_random.nextInt(list.length)];

  Duration _between(int minMs, int maxMs) =>
      Duration(milliseconds: minMs + _random.nextInt(maxMs - minMs));

  List<_User> _othersIn(_Chat chat, String except) => chat.members
      .where((m) => m != except)
      .map((m) => _users[m])
      .whereType<_User>()
      .toList();

  void _reactToDiscussion(_Chat chat, _Discussion disc, String authorId) {
    final others = _othersIn(chat, authorId);
    if (others.isEmpty) return;
    final liker = _pick(others);
    _scheduler(_between(1400, 2600), () => _like(disc, liker.id, like: true));
    final replier = _pick(others);
    _scheduler(_between(3200, 5600), () {
      if (disc.status == 'open') {
        _addReply(disc, replier, _pick(MockSeed.cannedReplies));
      }
    });
  }

  void _reactToReply(_Discussion disc, String replierId) {
    final chat = _chats[disc.chatId];
    if (chat == null || _random.nextDouble() > 0.6) return;
    final ownerId = '${disc.sender['_id']}';
    final candidate = ownerId != replierId && _users.containsKey(ownerId)
        ? _users[ownerId]!
        : _pick(_othersIn(chat, replierId));
    if (MockSeed.isDemoUser(candidate.id)) return;
    _scheduler(_between(3600, 6400), () {
      if (disc.status == 'open') {
        _addReply(disc, candidate, _pick(MockSeed.cannedFollowUps));
      }
    });
  }

  void _startPresence() {
    if (_presenceStarted || !lively) return;
    _presenceStarted = true;
    _scheduleSpontaneous();
    _schedulePresenceFlip();
  }

  void _scheduleSpontaneous() {
    _scheduler(_between(40000, 75000), () {
      if (!lively || _spontaneous >= 8) return;
      final groups = _chats.values.where((c) => c.isGroup).toList();
      final chat = _pick(groups);
      final authors = chat.members
          .where((m) => !MockSeed.isDemoUser(m))
          .map((m) => _users[m]!)
          .toList();
      if (authors.isEmpty) return;
      final author = _pick(authors);
      final disc = _addDiscussion(chat, author.sender,
          MockSeed.spontaneous[_spontaneous % MockSeed.spontaneous.length],
          'text', null);
      _spontaneous++;
      _publishDiscussion(chat, disc);
      _scheduleSpontaneous();
    });
  }

  void _schedulePresenceFlip() {
    _scheduler(_between(20000, 35000), () {
      if (!lively) return;
      final candidates =
          _users.keys.where((id) => !MockSeed.isDemoUser(id)).toList();
      final id = _pick(candidates);
      final human = _connections.values.any((c) => c.userId == id);
      if (!human) {
        if (_online.contains(id)) {
          _online.remove(id);
          _users[id]!.lastSeen = now;
          _broadcastAll({'type': 'userOffline', 'userId': id});
        } else {
          _online.add(id);
          _broadcastAll({
            'type': 'newConnection',
            'user': {'_id': id, 'name': _users[id]!.name},
          });
        }
      }
      _schedulePresenceFlip();
    });
  }
}
