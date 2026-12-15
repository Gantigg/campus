import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

// ===== ӨНГӨ =====
const kInk = Color(0xFF35131E),
    kDeep = Color(0xFF541D30),
    kDark = Color(0xFF70263F);
const kPri = Color(0xFF8D1538),
    kAcc = Color(0xFFA34C68),
    kSoft = Color(0xFFFBE9EE);

const studentDepartmentOptions = [
  'Програм хангамж',
  'Мэдээллийн систем',
  'Компьютерийн ухаан',
  'Кибер аюулгүй байдал',
  'Хиймэл оюун ухаан',
  'Бусад',
];

Color get appSurfaceColor =>
    app.isDarkMode ? const Color(0xFF291B22) : Colors.white;
Color get appRaisedSurfaceColor =>
    app.isDarkMode ? const Color(0xFF34232B) : const Color(0xFFFFFCFD);
Color get appTextColor => app.isDarkMode ? const Color(0xFFF8EAF0) : kInk;
Color get appMutedTextColor =>
    app.isDarkMode ? const Color(0xFFCAB8C0) : const Color(0xFF76666D);
Color get appSoftColor => app.isDarkMode ? const Color(0xFF402A34) : kSoft;
Color get appAccentColor => app.isDarkMode ? const Color(0xFFE0A0B2) : kPri;

BoxDecoration get gradient => BoxDecoration(
      gradient: LinearGradient(
        colors: app.isDarkMode
            ? const [
                Color(0xFF28151E),
                Color(0xFF4A2032),
                Color(0xFF792B47),
                Color(0xFF9A405D),
              ]
            : const [kInk, kDeep, kPri, kAcc],
        stops: const [0, .3, .68, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
    );

class SnowfallBanner extends StatelessWidget {
  const SnowfallBanner({
    super.key,
    required this.child,
    required this.decoration,
    this.margin,
    this.padding,
  });

  final Widget child;
  final BoxDecoration decoration;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final isWidgetTest =
        WidgetsBinding.instance.runtimeType.toString().contains('TestWidgets');
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: decoration,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: FractionallySizedBox(
                widthFactor: 0.9,
                heightFactor: 0.9,
                child: Opacity(
                  key: const ValueKey('snowfall-banner-lottie'),
                  opacity: 0.28,
                  child: Lottie.asset(
                    'assets/Let it snow.json',
                    fit: BoxFit.contain,
                    repeat: true,
                    animate: !isWidgetTest,
                  ),
                ),
              ),
            ),
          ),
          Padding(padding: padding ?? EdgeInsets.zero, child: child),
        ],
      ),
    );
  }
}

BoxDecoration cardBox() => BoxDecoration(
      color: appSurfaceColor,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: (app.isDarkMode ? Colors.black : kPri).withAlpha(
            (255 * (app.isDarkMode ? 0.22 : 0.10)).round(),
          ),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );

// ===== МОДЕЛЬ =====
enum Kind { sell, swap, free }

extension KindX on Kind {
  String get label => const {
        Kind.sell: 'Зарна',
        Kind.swap: 'Солилцоно',
        Kind.free: 'Үнэгүй',
      }[this]!;
  Color get color =>
      const {Kind.sell: kPri, Kind.swap: kDark, Kind.free: kAcc}[this]!;
}

enum ItemCategory {
  all,
  books,
  electronics,
  accessories,
  clothing,
  transport,
  sports,
}

extension ItemCategoryX on ItemCategory {
  String get label {
    switch (this) {
      case ItemCategory.all:
        return 'Бүгд';
      case ItemCategory.books:
        return 'Ном';
      case ItemCategory.electronics:
        return 'Электрон';
      case ItemCategory.accessories:
        return 'Аксессуар';
      case ItemCategory.clothing:
        return 'Хувцас';
      case ItemCategory.transport:
        return 'Унаа';
      case ItemCategory.sports:
        return 'Спорт';
    }
  }
}

class User {
  String name, code, pass, faculty, bio;
  String role;
  int? backendId;
  int year;
  Uint8List? img;
  String? imageUrl;
  bool? isOnline;
  User(
    this.name,
    this.code,
    this.pass,
    this.faculty,
    this.year, [
    this.bio = '',
    this.role = 'student',
    this.backendId,
  ]);

  String get roleLabel =>
      const {
        'student': 'Оюутан',
        'teacher': 'Багш',
        'office': 'Сургалтын алба',
        'admin': 'Админ',
      }[role] ??
      'Оюутан';
}

class Item {
  String name, desc, price, emoji;
  Kind kind;
  ItemCategory category;
  User owner;
  Uint8List? img;
  String? imageUrl;
  int? backendId;
  bool isFavorite = false;
  Item(
    this.name,
    this.desc,
    this.price,
    this.emoji,
    this.kind,
    this.owner, [
    this.img,
    this.category = ItemCategory.electronics,
    this.imageUrl,
    this.backendId,
  ]);
}

class Post {
  User author;
  String text;
  Uint8List? img;
  String? imageUrl;
  String category;
  final int? backendId;
  int likeCount = 0;
  bool likedByMe = false;
  bool showAllComments = false;
  final likes = <User>{};
  final comments = <(User, String)>[];
  Post(
    this.author,
    this.text, [
    this.img,
    this.imageUrl,
    this.category = 'Бусад',
    this.backendId,
  ]);
}

class Suggestion {
  String text;
  int votes;
  bool liked = false;
  Suggestion(this.text, this.votes);
}

class Job {
  final String id, emoji, title, company, pay, category;
  const Job(
      this.id, this.emoji, this.title, this.company, this.pay, this.category);
}

class Msg {
  final bool mine;
  final String text;
  final DateTime? createdAt;
  Msg(this.mine, this.text, [this.createdAt]);
}

class ChatThread {
  final User other;
  final String lastMessage;
  final DateTime? updatedAt;
  const ChatThread(this.other, this.lastMessage, this.updatedAt);
}

class AppNotification {
  final int id;
  final String kind;
  final String text;
  final String actorCode;
  final String actorName;
  final String? actorImage;
  final int? postId;
  final String? postImage;
  final DateTime? createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    required this.kind,
    required this.text,
    required this.actorCode,
    required this.actorName,
    required this.actorImage,
    required this.postId,
    required this.postImage,
    required this.createdAt,
    required this.isRead,
  });
}

const campusTips = [
  (
    '⏱️',
    '25 минутын төвлөрөл',
    'Нэг ажлаа сонгоод 25 минут төвлөрч, дараа нь богино завсарлаарай.',
  ),
  (
    '🧠',
    'Өөрийгөө шалгаж давт',
    'Хичээлээ хаагаад, гол санааг өөрийн үгээр тайлбарлаж үзээрэй.',
  ),
  (
    '🌱',
    'Нэг чухал алхмаас эхэл',
    'Олон ажлыг зэрэг эхлүүлэхийн оронд хамгийн чухлаасаа эхлээрэй.',
  ),
];
const jobs = [
  Job(
    'web-developer-internship',
    'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=800&q=80',
    'Вэб хөгжүүлэгчийн дадлага',
    'Мандах Софт',
    '600,000₮/сар',
    'Дадлага',
  ),
  Job(
    'part-time-tutor',
    'https://images.unsplash.com/photo-1523240795612-9a054b0db644?auto=format&fit=crop&w=800&q=80',
    'Хагас цагийн сургалтын туслах',
    'Номын сан',
    '7,000₮/цаг',
    'Цагийн ажил',
  ),
  Job(
    'content-smm',
    'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=800&q=80',
    'Контент бичигч / SMM',
    'Кафе Ч',
    '450,000₮/сар',
    'Контент',
  ),
];
const quotes = [
  'Өнөөдөр хийсэн жижиг алхам маргаашийн том амжилт болно 🌱',
  'Чи өөрийнхөө бодож байгаагаас илүү хүчтэй, чадалтай 💪',
  'Алдаа бол суралцах хамгийн сайн арга. Үргэлжлүүл! 🚀',
  'Нэг хичээл, нэг даалгавар — аажмаар ч тогтвортой 📚',
  'Өөртөө итгэ, чи чадна ✨',
  'Хэцүү өдөр ч өнгөрнө, чи улам хүчтэй болно 🌈',
];

// ===== ТӨЛӨВ (STATE) =====
class AppState extends ChangeNotifier {
  final _api = ApiService();
  final users = <String, User>{};
  final items = <Item>[], posts = <Post>[], sug = <Suggestion>[];
  final favs = <Item>{};
  final saved = <String>{};
  final chats = <String, List<Msg>>{};
  final chatThreads = <ChatThread>[];
  final notifications = <AppNotification>[];
  final studentSearchResults = <User>[];
  bool suggestionsLoading = false;
  bool suggestionsLoaded = false;
  bool suggestionsSubmitting = false;
  String? suggestionsError;
  bool savedJobsLoading = false;
  bool savedJobsLoaded = false;
  String? savedJobsError;
  Future<void> _savedJobsWriteQueue = Future<void>.value();
  final _clubApplicationRequests = <String>{};
  final _likingPostIds = <int>{};
  final _loadingMessageCodes = <String>{};
  User? me;
  bool itemsLoading = false;
  bool itemsLoaded = false;
  final darkMode = ValueNotifier<bool>(false);
  bool get isDarkMode => darkMode.value;
  String? itemsError;
  bool postsLoading = false;
  bool postsLoaded = false;
  String? postsError;
  bool conversationsLoading = false;
  bool conversationsLoaded = false;
  String? conversationsError;
  bool notificationsLoading = false;
  bool notificationsLoaded = false;
  String? notificationsError;
  bool presenceLoading = false;
  String? presenceError;
  bool studentSearchLoading = false;
  String? studentSearchError;
  int _studentSearchRequestId = 0;
  int get unreadNotificationCount =>
      notifications.where((notification) => !notification.isRead).length;
  Map<String, int> _categoryIds = {};
  int campusTipIdx = 0, quoteIdx = DateTime.now().day;
  String homeJobFilter = 'Бүгд';

  AppState() {
    final a = User(
      'Анударь',
      'B230910001',
      '1234',
      'Програм хангамж',
      2,
      'Номоо солилцох дуртай 📚',
    );
    final t = User('Тэмүүжин', 'B230910002', '1234', 'Мэдээллийн систем', 3);
    final n = User('Номин', 'B230910003', '1234', 'Компьютерын ухаан', 1);
    final d = User(
      'Демо Оюутан',
      'B240101001',
      '1234',
      'Програм хангамж',
      3,
      'Сайн байна уу 👋',
    );
    for (final u in [a, t, n, d]) {
      users[u.code] = u;
    }
  }

  Future<void> loadItems({bool force = false}) async {
    if (itemsLoading || (itemsLoaded && !force)) return;
    itemsLoading = true;
    itemsError = null;
    notifyListeners();
    try {
      await _loadCategoryIds();
      final data = await _api.fetchItems();
      items
        ..clear()
        ..addAll(data.map(_itemFromApi));
      favs
        ..clear()
        ..addAll(items.where((item) => item.isFavorite));
      itemsLoaded = true;
    } on Exception catch (error) {
      itemsError = error.toString();
    } finally {
      itemsLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPosts({bool force = false}) async {
    if (postsLoading || (postsLoaded && !force)) return;
    postsLoading = true;
    postsError = null;
    notifyListeners();
    try {
      final data = await _api.fetchPosts();
      posts.removeWhere((post) => post.backendId != null);
      posts.insertAll(0, data.map(_postFromApi));
      postsLoaded = true;
    } on Exception catch (error) {
      postsError = error.toString();
    } finally {
      postsLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSuggestions({bool force = false}) async {
    if (suggestionsLoading || (suggestionsLoaded && !force)) return;
    suggestionsLoading = true;
    suggestionsError = null;
    notifyListeners();
    try {
      final data = await _api.fetchSuggestions();
      sug
        ..clear()
        ..addAll(data.map(_suggestionFromApi));
      suggestionsLoaded = true;
    } on Exception catch (error) {
      suggestionsError = error.toString();
    } finally {
      suggestionsLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSavedJobs({bool force = false}) async {
    final studentCode = me?.code;
    if (studentCode == null ||
        savedJobsLoading ||
        (savedJobsLoaded && !force)) {
      return;
    }

    savedJobsLoading = true;
    savedJobsError = null;
    notifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance();
      final storedIds =
          preferences.getStringList('saved_job_ads_$studentCode') ??
              const <String>[];
      final knownIds = jobs.map((job) => job.id).toSet();
      if (me?.code == studentCode) {
        saved
          ..clear()
          ..addAll(storedIds.where(knownIds.contains));
        savedJobsLoaded = true;
      }
    } on Exception catch (error) {
      if (me?.code == studentCode) savedJobsError = error.toString();
    } finally {
      if (me?.code == studentCode) {
        savedJobsLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> setJobSaved(String jobId, bool isSaved) {
    final studentCode = me?.code;
    if (studentCode == null) {
      throw const ApiException('Зар хадгалахын тулд нэвтэрнэ үү.');
    }
    if (!jobs.any((job) => job.id == jobId)) {
      throw const ApiException('Хадгалах ажлын зар олдсонгүй.');
    }

    final operation = _savedJobsWriteQueue.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      final key = 'saved_job_ads_$studentCode';
      final storedIds =
          (preferences.getStringList(key) ?? const <String>[]).toSet();
      if (isSaved) {
        storedIds.add(jobId);
      } else {
        storedIds.remove(jobId);
      }
      final savedIds = storedIds.toList()..sort();
      if (!await preferences.setStringList(key, savedIds)) {
        throw const ApiException('Ажлын зарын хадгалалтыг бичиж чадсангүй.');
      }

      if (me?.code == studentCode) {
        if (isSaved) {
          saved.add(jobId);
        } else {
          saved.remove(jobId);
        }
        savedJobsLoaded = true;
        savedJobsError = null;
        notifyListeners();
      }
    });
    _savedJobsWriteQueue = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> submitSuggestion(String text) async {
    if (me == null) {
      throw const ApiException('Санал илгээхийн тулд нэвтэрнэ үү.');
    }
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      throw const ApiException('Саналаа бичнэ үү.');
    }
    if (suggestionsSubmitting) {
      throw const ApiException('Санал хадгалж байна. Түр хүлээнэ үү.');
    }

    suggestionsSubmitting = true;
    notifyListeners();
    try {
      final data = await _api.createSuggestion(trimmedText);
      sug.insert(0, _suggestionFromApi(data));
      suggestionsLoaded = true;
    } finally {
      suggestionsSubmitting = false;
      notifyListeners();
    }
  }

  Suggestion _suggestionFromApi(Map<String, dynamic> data) {
    final text = data['text'];
    if (text is! String || text.trim().isEmpty) {
      throw const ApiException('Саналын текст хоосон эсвэл буруу байна.');
    }
    return Suggestion(text, data['votes'] as int? ?? 0);
  }

  Future<Post> createPost({
    required String text,
    required String category,
    Uint8List? image,
  }) async {
    if (me == null) {
      throw const ApiException('Нийтлэл нэмэхийн тулд нэвтэрнэ үү.');
    }
    final data = await _api.createPost(
      text: text,
      category: category,
      image: image,
    );
    final post = _postFromApi(data);
    post.img = image;
    posts.insert(0, post);
    postsLoaded = true;
    notifyListeners();
    return post;
  }

  Future<void> updatePost(Post post, String text) async {
    final postId = post.backendId;
    if (postId == null) {
      throw const ApiException('Пост серверт хадгалагдаагүй байна.');
    }
    await _api.updatePost(postId: postId, text: text);
    post.text = text;
    notifyListeners();
  }

  Future<void> deletePost(Post post) async {
    final postId = post.backendId;
    if (postId == null) {
      throw const ApiException('Пост серверт хадгалагдаагүй байна.');
    }
    await _api.deletePost(postId);
    posts.remove(post);
    notifyListeners();
  }

  Post _postFromApi(Map<String, dynamic> data) {
    final name = data['author_name'] as String? ?? 'Оюутан';
    final code = data['author_code'] as String? ?? 'remote-$name';
    final department = data['department'] as String? ?? '';
    final course = data['course'] as String? ?? '';
    final year =
        int.tryParse(RegExp(r'\d+').firstMatch(course)?.group(0) ?? '') ?? 1;
    final authorImage = data['author_image'] as String?;
    User author;
    if (me != null && me!.code == code) {
      author = me!;
    } else {
      author = users.putIfAbsent(
        code,
        () => User(name, code, '', department, year),
      );
      author
        ..name = name
        ..faculty = department
        ..year = year
        ..imageUrl = authorImage ?? author.imageUrl;
    }

    final image = data['image'] as String?;
    final post = Post(
      author,
      data['text'] as String? ?? '',
      null,
      image == null || image.isEmpty ? null : image,
      data['category'] as String? ?? 'Бусад',
      data['id'] as int?,
    );
    post
      ..likeCount = data['like_count'] as int? ?? 0
      ..likedByMe = data['liked_by_me'] as bool? ?? false;
    if (post.likedByMe && me != null) post.likes.add(me!);

    final comments = data['comments'];
    if (comments is List) {
      for (final entry in comments.whereType<Map<String, dynamic>>()) {
        final commenter = _userForCode(
          entry['author_code'] as String? ?? '',
          entry['author_name'] as String? ?? 'Оюутан',
        );
        post.comments.add((commenter, entry['text'] as String? ?? ''));
      }
    }
    return post;
  }

  User _userForCode(String code, String name) {
    if (me != null && me!.code == code) return me!;
    return users.putIfAbsent(code, () => User(name, code, '', '', 1))
      ..name = name;
  }

  Future<void> togglePostLike(Post post) async {
    final postId = post.backendId;
    if (postId != null) {
      if (!_likingPostIds.add(postId)) return;
      try {
        final result = await _api.togglePostLike(postId);
        post
          ..likedByMe = result['liked'] as bool? ?? false
          ..likeCount = result['like_count'] as int? ?? post.likeCount;
        if (me != null) {
          post.likedByMe ? post.likes.add(me!) : post.likes.remove(me);
        }
      } finally {
        _likingPostIds.remove(postId);
      }
    } else {
      if (me == null) {
        throw const ApiException('Like дарахын тулд нэвтэрнэ үү.');
      }
      post.likedByMe = !post.likedByMe;
      post.likeCount += post.likedByMe ? 1 : -1;
      post.likedByMe ? post.likes.add(me!) : post.likes.remove(me);
    }
    notifyListeners();
  }

  Future<void> addPostComment(Post post, String text) async {
    final user = me;
    if (user == null) {
      throw const ApiException('Сэтгэгдэл бичихийн тулд нэвтэрнэ үү.');
    }
    final postId = post.backendId;
    if (postId == null) {
      post.comments.add((user, text));
    } else {
      final result = await _api.addPostComment(postId: postId, text: text);
      final author = _userForCode(
        result['author_code'] as String? ?? user.code,
        result['author_name'] as String? ?? user.name,
      );
      post.comments.add((author, result['text'] as String? ?? text));
    }
    notifyListeners();
  }

  Future<void> loadNotifications({bool force = false}) async {
    if (notificationsLoading || (notificationsLoaded && !force)) return;
    notificationsLoading = true;
    notificationsError = null;
    notifyListeners();
    try {
      final data = await _api.fetchNotifications();
      notifications
        ..clear()
        ..addAll(
          data.map(
            (entry) => AppNotification(
              id: entry['id'] as int,
              kind: entry['kind'] as String? ?? '',
              text: entry['text'] as String? ?? '',
              actorCode: entry['actor_code'] as String? ?? '',
              actorName: entry['actor_name'] as String? ?? 'Оюутан',
              actorImage: entry['actor_image'] as String?,
              postId: entry['post_id'] as int?,
              postImage: entry['post_image'] as String?,
              createdAt: DateTime.tryParse(
                entry['created_at'] as String? ?? '',
              ),
              isRead: entry['is_read'] as bool? ?? false,
            ),
          ),
        );
      notificationsLoaded = true;
    } on Exception catch (error) {
      notificationsError = error.toString();
    } finally {
      notificationsLoading = false;
      notifyListeners();
    }
  }

  Future<void> markNotificationsRead() async {
    await _api.markNotificationsRead();
    for (final notification in notifications) {
      notification.isRead = true;
    }
    notifyListeners();
  }

  Future<void> refreshPresence() async {
    if (me == null || presenceLoading) return;
    presenceLoading = true;
    presenceError = null;
    try {
      final onlineCodes = await _api.sendPresenceHeartbeat();
      for (final user in users.values) {
        user.isOnline = onlineCodes.contains(user.code);
      }
    } on Exception catch (error) {
      presenceError = error.toString();
    } finally {
      presenceLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchStudents(String query) async {
    final requestId = ++_studentSearchRequestId;
    studentSearchLoading = true;
    studentSearchError = null;
    notifyListeners();
    try {
      final data = await _api.searchStudents(query);
      if (requestId != _studentSearchRequestId) return;
      studentSearchResults
        ..clear()
        ..addAll(
          data.map((entry) {
            final code = entry['student_code'] as String? ?? '';
            final name = entry['name'] as String? ?? code;
            final user = _userForCode(code, name)
              ..faculty = entry['department'] as String? ?? ''
              ..year = int.tryParse(
                    RegExp(r'\d+')
                            .firstMatch(entry['course'] as String? ?? '')
                            ?.group(0) ??
                        '',
                  ) ??
                  1
              ..imageUrl = entry['image'] as String?
              ..isOnline = entry['is_online'] as bool?;
            return user;
          }),
        );
    } on Exception catch (error) {
      if (requestId == _studentSearchRequestId) {
        studentSearchError = error.toString();
      }
    } finally {
      if (requestId == _studentSearchRequestId) {
        studentSearchLoading = false;
        notifyListeners();
      }
    }
  }

  void clearStudentSearchResults() {
    _studentSearchRequestId++;
    studentSearchResults.clear();
    studentSearchLoading = false;
    studentSearchError = null;
    notifyListeners();
  }

  Future<void> loadConversations({bool force = false}) async {
    if (conversationsLoading || (conversationsLoaded && !force)) return;
    conversationsLoading = true;
    conversationsError = null;
    notifyListeners();
    try {
      final data = await _api.fetchConversations();
      chatThreads
        ..clear()
        ..addAll(
          data.map((entry) {
            final other = _chatUserFromApi(entry);
            final updatedAt = DateTime.tryParse(
              entry['created_at'] as String? ?? '',
            );
            return ChatThread(
              other,
              entry['last_message'] as String? ?? '',
              updatedAt,
            );
          }),
        );
      conversationsLoaded = true;
    } on Exception catch (error) {
      conversationsError = error.toString();
    } finally {
      conversationsLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages(User other, {bool force = false}) async {
    if (_loadingMessageCodes.contains(other.code) ||
        (!force && chats.containsKey(other.code))) {
      return;
    }
    _loadingMessageCodes.add(other.code);
    try {
      final data = await _api.fetchMessages(other.code);
      chats[other.code] = data.map((entry) {
        return Msg(
          entry['sender_code'] == me?.code,
          entry['text'] as String? ?? '',
          DateTime.tryParse(entry['created_at'] as String? ?? ''),
        );
      }).toList();
      notifyListeners();
    } finally {
      _loadingMessageCodes.remove(other.code);
    }
  }

  Future<void> sendMessage(User other, String text) async {
    if (me == null) {
      throw const ApiException('Мессеж бичихийн тулд нэвтэрнэ үү.');
    }
    final data = await _api.sendMessage(recipientCode: other.code, text: text);
    final messages = chats.putIfAbsent(other.code, () => []);
    messages.add(
      Msg(
        data['sender_code'] == me!.code,
        data['text'] as String? ?? text,
        DateTime.tryParse(data['created_at'] as String? ?? ''),
      ),
    );
    chatThreads.removeWhere((thread) => thread.other.code == other.code);
    chatThreads.insert(
      0,
      ChatThread(
        other,
        data['text'] as String? ?? text,
        DateTime.tryParse(data['created_at'] as String? ?? ''),
      ),
    );
    conversationsLoaded = true;
    notifyListeners();
  }

  User _chatUserFromApi(Map<String, dynamic> data) {
    final code = data['student_code'] as String? ?? '';
    final name = data['name'] as String? ?? code;
    final department = data['department'] as String? ?? '';
    final course = data['course'] as String? ?? '';
    final year =
        int.tryParse(RegExp(r'\d+').firstMatch(course)?.group(0) ?? '') ?? 1;
    if (me != null && me!.code == code) return me!;
    final user = users.putIfAbsent(
      code,
      () => User(name, code, '', department, year),
    );
    user
      ..name = name
      ..faculty = department
      ..year = year
      ..imageUrl = data['image'] as String?;
    return user;
  }

  Future<void> updateProfileImage(Uint8List image) async {
    final user = me;
    if (user == null) {
      throw const ApiException('Зураг хадгалахын тулд нэвтэрнэ үү.');
    }
    final profile = await _api.updateProfileImage(image);
    user
      ..img = image
      ..imageUrl = profile['image'] as String?;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String department,
    required int year,
    required String bio,
    Uint8List? image,
  }) async {
    final user = me;
    if (user == null) {
      throw const ApiException('Профайл засахын тулд нэвтэрнэ үү.');
    }
    final nameParts = name.trim().split(RegExp(r'\s+'));
    final lastName = nameParts.length > 1 ? nameParts.first : '';
    final firstName =
        nameParts.length > 1 ? nameParts.skip(1).join(' ') : nameParts.first;
    final profile = await _api.updateProfile(
      firstName: firstName,
      lastName: lastName,
      department: department,
      course: '$year-р курс',
      bio: bio,
      image: image,
    );
    final updatedLastName = profile['last_name'] as String? ?? lastName;
    final updatedFirstName = profile['first_name'] as String? ?? firstName;
    user
      ..name = '$updatedLastName $updatedFirstName'.trim()
      ..faculty = profile['department'] as String? ?? department
      ..year = int.tryParse(
            RegExp(r'\d+')
                    .firstMatch(profile['course'] as String? ?? '')
                    ?.group(0) ??
                '',
          ) ??
          year
      ..bio = profile['bio'] as String? ?? bio;
    if (image != null) {
      user
        ..img = image
        ..imageUrl = profile['image'] as String?;
    }
    notifyListeners();
  }

  Future<({Item item, String? imageError})> createListing({
    required String title,
    required String description,
    required String price,
    required Kind kind,
    required ItemCategory category,
    required Uint8List image,
  }) async {
    final owner = me;
    if (owner == null) {
      throw const ApiException('Зар нэмэхийн тулд нэвтэрнэ үү.');
    }
    if (_categoryIds.isEmpty) await _loadCategoryIds();
    final backendCategoryName = switch (category) {
      ItemCategory.electronics => 'Электроник',
      ItemCategory.accessories => 'Бусад',
      _ => category.label,
    };
    final categoryId = _categoryIds[backendCategoryName];
    if (categoryId == null) {
      throw ApiException('Backend-д "$backendCategoryName" ангилал олдсонгүй.');
    }

    final normalizedPrice =
        price.replaceAll(',', '').replaceAll(RegExp(r'[^0-9.]'), '');
    final data = await _api.createItem(
      title: title,
      description: description,
      price: kind == Kind.sell && normalizedPrice.isNotEmpty
          ? normalizedPrice
          : '0',
      kind: kind.name,
      ownerName: owner.name,
      categoryId: categoryId,
    );
    final item = _itemFromApi(data);
    items.insert(0, item);
    notifyListeners();
    final itemId = item.backendId;
    final imageError = image.isEmpty
        ? null
        : itemId == null
            ? 'Серверээс зарын ID ирсэнгүй.'
            : await _api.tryUploadItemImage(itemId, image);
    if (image.isNotEmpty && imageError == null) {
      item.img = image;
    }
    return (item: item, imageError: imageError);
  }

  Future<void> deleteListing(Item item) async {
    final id = item.backendId;
    if (id == null) {
      throw const ApiException('Зарын серверийн ID олдсонгүй.');
    }
    await _api.deleteItem(id);
    items.remove(item);
    favs.remove(item);
    notifyListeners();
  }

  Future<void> _loadCategoryIds() async {
    final categories = await _api.fetchCategories();
    _categoryIds = {
      for (final category in categories)
        if (category['name'] is String && category['id'] is int)
          category['name'] as String: category['id'] as int,
    };
  }

  Item _itemFromApi(Map<String, dynamic> data) {
    final ownerName = data['owner_name'] as String? ?? 'Оюутан';
    final ownerCode = data['owner_code'] as String?;
    final ownerDepartment = data['owner_department'] as String? ?? '';
    final ownerCourse = data['owner_course'] as String? ?? '';
    final ownerYear =
        int.tryParse(RegExp(r'\d+').firstMatch(ownerCourse)?.group(0) ?? '') ??
            1;
    User owner;
    final ownerImage = data['owner_image'] as String?;
    if (me != null && (ownerCode == me!.code || ownerName == me!.name)) {
      owner = me!;
    } else {
      final code = ownerCode ?? 'remote-$ownerName';
      owner = users.putIfAbsent(
        code,
        () => User(ownerName, code, '', ownerDepartment, ownerYear),
      );
      owner
        ..name = ownerName
        ..faculty = ownerDepartment
        ..year = ownerYear
        ..imageUrl = ownerImage ?? owner.imageUrl;
    }
    final categoryName = data['category_name'] as String? ?? '';
    final category = ItemCategory.values.firstWhere(
      (value) => value != ItemCategory.all && value.label == categoryName,
      orElse: () => ItemCategory.electronics,
    );
    final kind = Kind.values.firstWhere(
      (value) => value.name == data['kind'],
      orElse: () => Kind.sell,
    );
    final amount = double.tryParse('${data['price'] ?? 0}') ?? 0;
    final formattedAmount = amount
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
    final price = switch (kind) {
      Kind.sell => '$formattedAmount₮',
      Kind.swap => Kind.swap.label,
      Kind.free => Kind.free.label,
    };
    final image = data['image'] as String?;
    final imageUrl =
        (image == null || image.isEmpty) ? data['image_url'] as String? : image;

    final item = Item(
      data['title'] as String? ?? '',
      data['description'] as String? ?? '',
      price,
      '',
      kind,
      owner,
      null,
      category,
      imageUrl,
      data['id'] as int?,
    );
    item.isFavorite = data['is_favorite'] as bool? ?? false;
    return item;
  }

  Future<void> toggleFavorite(Item item) async {
    final itemId = item.backendId;
    final saved = itemId == null
        ? !item.isFavorite
        : (await _api.toggleItemFavorite(itemId))['is_favorite'] as bool;
    item.isFavorite = saved;
    if (saved) {
      favs.add(item);
    } else {
      favs.remove(item);
    }
    notifyListeners();
  }

  Future<void> login(String code, String password) async {
    final profile = await _api.login(studentCode: code, password: password);
    final studentCode = (profile['student_code'] ?? code).toString();
    final firstName = (profile['first_name'] ?? '').toString().trim();
    final lastName = (profile['last_name'] ?? '').toString().trim();
    final fullName = '$lastName $firstName'.trim();
    final course = RegExp(r'\d+')
        .firstMatch((profile['course'] ?? '').toString())
        ?.group(0);
    final user = User(
      fullName.isEmpty ? studentCode : fullName,
      studentCode,
      '',
      (profile['department'] ?? '').toString(),
      int.tryParse(course ?? '') ?? 1,
      '',
      (profile['role'] ?? 'student').toString(),
      profile['id'] as int?,
    );
    user.imageUrl = profile['image'] as String?;
    user.bio = profile['bio'] as String? ?? '';
    users[studentCode] = user;
    me = user;
    notifyListeners();
  }

  Future<void> registerStudent({
    required String lastName,
    required String firstName,
    required String studentCode,
    required String phoneNumber,
    required String email,
    required String password,
    required String confirmPassword,
    required String course,
    required String department,
  }) {
    return _api.registerStudent(
      lastName: lastName,
      firstName: firstName,
      studentCode: studentCode,
      phoneNumber: phoneNumber,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      course: course,
      department: department,
    );
  }

  Future<void> verifyEmail({
    required String email,
    required String code,
  }) {
    return _api.verifyEmail(email: email, code: code);
  }

  Future<void> resendVerificationEmail({required String email}) {
    return _api.resendVerificationEmail(email: email);
  }

  Future<List<Map<String, dynamic>>> fetchMyTuitionBalances() {
    if (me == null) {
      throw const ApiException('Төлбөрийн мэдээлэл харахын тулд нэвтэрнэ үү.');
    }
    return _api.fetchMyTuitionBalances();
  }

  Future<Map<String, String>> fetchSchoolInfo(String question) =>
      _api.fetchSchoolInfo(question);

  bool hasClubApplication(String clubId) {
    final studentCode = me?.code;
    return studentCode != null &&
        _clubApplicationRequests.contains('$studentCode::$clubId');
  }

  bool submitClubApplication(String clubId) {
    final studentCode = me?.code;
    if (studentCode == null) {
      throw const ApiException('Клубт бүртгүүлэхийн тулд нэвтэрнэ үү.');
    }
    final submitted = _clubApplicationRequests.add('$studentCode::$clubId');
    if (submitted) notifyListeners();
    return submitted;
  }

  void logout() {
    _api.clearSession();
    me = null;
    items.clear();
    posts.clear();
    favs.clear();
    saved.clear();
    savedJobsLoaded = false;
    savedJobsError = null;
    savedJobsLoading = false;
    _clubApplicationRequests.clear();
    sug.clear();
    suggestionsSubmitting = false;
    suggestionsLoaded = false;
    suggestionsError = null;
    itemsLoaded = false;
    postsLoaded = false;
    itemsError = null;
    postsError = null;
    for (final user in users.values) {
      user.isOnline = null;
    }
    chats.clear();
    chatThreads.clear();
    notifications.clear();
    _loadingMessageCodes.clear();
    conversationsLoaded = false;
    notificationsLoaded = false;
    notificationsError = null;
    conversationsError = null;
    notifyListeners();
  }

  void change() => notifyListeners();

  void toggleTheme() {
    darkMode.value = !darkMode.value;
    notifyListeners();
  }
}

final app = AppState();

// ===== ТУСЛАХ ФУНКЦ =====
Future<Uint8List?> pickImage() async {
  final x = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 800,
    imageQuality: 80,
  );
  return x?.readAsBytes();
}

Widget avatar(
  User? u, {
  double r = 20,
  String? fallback,
  bool showOnline = false,
}) {
  late final Widget image;
  if (u?.img != null) {
    image = CircleAvatar(radius: r, backgroundImage: MemoryImage(u!.img!));
  } else {
    final n = u?.name ?? fallback ?? '?';
    final initial = n.isEmpty ? '?' : n[0].toUpperCase();
    if (u?.imageUrl != null) {
      image = CircleAvatar(
        radius: r,
        backgroundColor: kPri,
        child: ClipOval(
          child: Image.network(
            u!.imageUrl!,
            width: r * 2,
            height: r * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Text(
              initial,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: r * .9,
              ),
            ),
          ),
        ),
      );
    } else {
      image = CircleAvatar(
        radius: r,
        backgroundColor: kPri,
        child: Text(
          initial,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: r * .9,
          ),
        ),
      );
    }
  }

  if (!showOnline || u?.isOnline == null) return image;
  return Stack(
    clipBehavior: Clip.none,
    children: [
      image,
      Positioned(
        right: 0,
        bottom: 0,
        child: Container(
          width: r * .52,
          height: r * .52,
          decoration: BoxDecoration(
            color: u!.isOnline! ? const Color(0xFF21C573) : Colors.grey,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ),
    ],
  );
}

User? userByName(String n) {
  for (final u in app.users.values) {
    if (u.name == n) return u;
  }
  return null;
}

Widget photoPicker(
  Uint8List? img,
  VoidCallback onTap, {
  String label = 'Зураг оруулах',
}) =>
    Column(
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            foregroundColor: kPri,
            side: const BorderSide(color: kPri),
          ),
          onPressed: onTap,
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(img == null ? label : 'Зураг солих'),
        ),
        if (img != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(
                img,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
      ],
    );

Future<String?> textDialog(BuildContext c, String title, String hint) {
  final t = TextEditingController();
  return showDialog<String>(
    context: c,
    barrierColor: kInk.withAlpha(150),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                  color: Colors.black38,
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: t,
              autofocus: true,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: hint,
                filled: true,
                fillColor: const Color(0xFFF9F5F6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: kPri,
                      side: const BorderSide(color: kPri),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Болих'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx, t.text.trim()),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      backgroundColor: kPri,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Илгээх'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget title(String t) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(
        t,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: appTextColor,
        ),
      ),
    );

// ===== ШИНЭЧЛЭГДСЭН ЗАР НЭМЭХ ЦОНХ (ADD ITEM SHEET) =====
void addItemSheet(BuildContext context) {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController();
  Kind selectedKind = Kind.sell;
  ItemCategory selectedCategory = ItemCategory.books;
  Uint8List? img;
  bool saving = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setM) => SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.9,
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.viewInsetsOf(ctx).bottom + 16,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Шинэ зар нэмэх 📢',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: Kind.values.map((kind) {
                    bool isSelected = selectedKind == kind;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setM(() => selectedKind = kind),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                                isSelected ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: isSelected
                                ? [
                                    const BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Text(
                            kind.label,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? kPri : Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Ангилал',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in ItemCategory.values.where(
                    (category) => category != ItemCategory.all,
                  ))
                    ChoiceChip(
                      label: Text(category.label),
                      selected: selectedCategory == category,
                      selectedColor: kPri,
                      labelStyle: TextStyle(
                        color:
                            selectedCategory == category ? Colors.white : kInk,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) =>
                          setM(() => selectedCategory = category),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: () async {
                  final b = await pickImage();
                  if (b != null) setM(() => img = b);
                },
                child: Container(
                  height: 110,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: img != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(img!, fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              color: kPri,
                              size: 28,
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Зураг оруулах',
                              style: TextStyle(
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Зарын гарчиг / Нэр',
                  hintText: 'Жишээ: Math ном зарна',
                  filled: true,
                  fillColor: const Color(0xFFF8F9FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Дэлгэрэнгүй тайлбар',
                  hintText: 'Барааны төлөв байдал...',
                  filled: true,
                  fillColor: const Color(0xFFF8F9FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (selectedKind == Kind.sell) ...[
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Үнэ (₮)',
                    hintText: '25,000₮',
                    filled: true,
                    fillColor: const Color(0xFFF8F9FA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: kPri,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  if (saving) return;
                  if (titleController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Зарын нэрээ оруулна уу.')),
                    );
                    return;
                  }
                  if (app.me == null) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('Зар нэмэхийн тулд эхлээд нэвтэрнэ үү.'),
                      ),
                    );
                    return;
                  }
                  try {
                    setM(() => saving = true);
                    final result = await app.createListing(
                      title: titleController.text.trim(),
                      description: descController.text.trim(),
                      price: priceController.text,
                      kind: selectedKind,
                      category: selectedCategory,
                      image: img ?? Uint8List(0),
                    );
                    result.item.category = selectedCategory;
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      if (result.imageError != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Зар хадгалагдлаа. Зураг хадгалагдсангүй: '
                              '${result.imageError}',
                            ),
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    if (ctx.mounted) {
                      setM(() => saving = false);
                      ScaffoldMessenger.of(ctx)
                          .showSnackBar(SnackBar(content: Text('Алдаа: $e')));
                    }
                  }
                },
                child: saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Нийтлэх',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
    ),
  );
}
