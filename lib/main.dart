import 'dart:async';

import 'package:flutter/material.dart';

import 'login.dart';
import 'register.dart';

import 'package:liquid_bottom_nav_bar/liquid_bottom_nav_bar.dart';
import 'chat_page.dart' as direct_chat;
import 'forget_password.dart';
import 'models.dart';
import 'notifications.dart';
import 'nuur.dart';
import 'zar_chat.dart';
import 'profile.dart';

const kInk = Color(0xFF35131E);
const kDeep = Color(0xFF541D30);
const kDark = Color(0xFF70263F);
const kPri = Color(0xFF8D1538);
const kAcc = Color(0xFFA34C68);
const kSoft = Color(0xFFFBE9EE);

void main() => runApp(const CampusApp());

class CampusApp extends StatelessWidget {
  const CampusApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: app.darkMode,
        builder: (_, isDarkMode, __) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Campus Hub',
          routes: {
            '/login': (_) => const SchoolLoginScreen(),
            '/register': (_) => const SchoolRegisterScreen(),
            '/forgot-password': (_) => const ForgotPasswordScreen(),
          },
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: kPri,
              brightness: Brightness.light,
            ).copyWith(
              primary: kPri,
              secondary: kAcc,
              surface: const Color(0xFFFFFCFD),
              onSurface: kInk,
            ),
            scaffoldBackgroundColor: const Color(0xFFFFF8F9),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFFFF8F9),
              foregroundColor: kInk,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFB96882),
              brightness: Brightness.dark,
            ).copyWith(
              primary: const Color(0xFFE0A0B2),
              secondary: const Color(0xFFC67B91),
              surface: const Color(0xFF291B22),
              onSurface: const Color(0xFFF8EAF0),
            ),
            scaffoldBackgroundColor: const Color(0xFF1B1116),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1B1116),
              foregroundColor: Color(0xFFF8EAF0),
            ),
          ),
          home: ListenableBuilder(
            listenable: app,
            builder: (_, __) =>
                app.me == null ? const SchoolLoginScreen() : const Shell(),
          ),
        ),
      );
}

// ===== ДООД ЦЭС (SHELL) =====
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int idx = 0;
  final _profileDestinationKey = GlobalKey();
  Timer? _notificationTimer;
  Timer? _conversationTimer;
  Timer? _presenceTimer;
  Timer? _toastTimer;
  OverlayEntry? _notificationToast;
  bool _isAppActive = true;
  int _boardFocusVersion = 0;
  int? _pendingBoardPostId;

  static const _baseItems = <LiquidNavItem>[
    LiquidNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'Нүүр',
    ),
    LiquidNavItem(
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront,
      label: 'Зар',
    ),
    LiquidNavItem(
      icon: Icons.forum_outlined,
      activeIcon: Icons.forum,
      label: 'Самбар',
    ),
    LiquidNavItem(
      icon: Icons.chat_bubble_outline,
      activeIcon: Icons.chat_bubble,
      label: 'Чат',
    ),
    LiquidNavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'Профайл',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_pollNotifications());
        unawaited(app.loadConversations());
        unawaited(app.refreshPresence());
      }
    });
    _notificationTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) {
        if (_isAppActive) unawaited(_pollNotifications());
      },
    );
    _conversationTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) {
        if (_isAppActive) {
          unawaited(app.loadConversations(force: true));
        }
      },
    );
    _presenceTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) {
        if (_isAppActive) unawaited(app.refreshPresence());
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppActive = state == AppLifecycleState.resumed;
    if (_isAppActive) {
      unawaited(_pollNotifications());
      unawaited(app.loadConversations(force: true));
      unawaited(app.refreshPresence());
    }
  }

  Future<void> _pollNotifications() async {
    final previousIds =
        app.notifications.map((notification) => notification.id).toSet();
    final hadLoadedNotifications = app.notificationsLoaded;
    await app.loadNotifications(force: true);
    if (!mounted || !hadLoadedNotifications || app.notificationsError != null) {
      return;
    }

    AppNotification? latest;
    for (final notification in app.notifications) {
      if (!previousIds.contains(notification.id)) {
        latest = notification;
        break;
      }
    }
    if (latest != null) _showNotificationToast(latest);
  }

  void _showNotificationToast(AppNotification notification) {
    _dismissNotificationToast();
    final actor = app.users.putIfAbsent(
      notification.actorCode,
      () => User(notification.actorName, notification.actorCode, '', '', 1),
    );
    actor
      ..name = notification.actorName
      ..imageUrl = notification.actorImage;
    final icon = switch (notification.kind) {
      'message' => Icons.chat_bubble,
      'like' => Icons.favorite,
      'comment' => Icons.mode_comment,
      _ => Icons.notifications,
    };
    final accent = notification.kind == 'like' ? const Color(0xFFE94057) : kPri;

    _notificationToast = OverlayEntry(
      builder: (context) => Positioned(
        top: 0,
        left: 12,
        right: 12,
        child: SafeArea(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: -0.12, end: 0),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, offset, child) => Transform.translate(
              offset: Offset(0, offset * 100),
              child: child,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  _dismissNotificationToast();
                  unawaited(_openNotification(notification));
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: kInk.withAlpha(35),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(color: kSoft),
                  ),
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          avatar(actor, r: 23, showOnline: true),
                          Positioned(
                            right: -3,
                            bottom: -2,
                            child: Container(
                              width: 19,
                              height: 19,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: Icon(icon, size: 10, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              notification.actorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: kInk,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              notification.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Одоо · Харах',
                              style: TextStyle(
                                color: kPri,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (notification.postImage != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              notification.postImage!,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                icon,
                                color: accent,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_notificationToast!);
    _toastTimer = Timer(
      const Duration(seconds: 5),
      _dismissNotificationToast,
    );
  }

  void _dismissNotificationToast() {
    _toastTimer?.cancel();
    _toastTimer = null;
    _notificationToast?.remove();
    _notificationToast = null;
  }

  Future<void> _openNotification(AppNotification notification) async {
    if (!mounted) return;
    if (notification.kind == 'message') {
      final actor = app.users[notification.actorCode];
      if (actor == null) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => direct_chat.ChatPage(actor)),
      );
    } else {
      _pendingBoardPostId = notification.postId;
      _boardFocusVersion++;
      final requestVersion = _boardFocusVersion;
      setState(() => idx = 2);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _boardFocusVersion == requestVersion) {
          _pendingBoardPostId = null;
        }
      });
    }
  }

  void _openNotifications() {
    unawaited(
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              NotificationsPage(onOpenNotification: _openNotification),
        ),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => idx = index);
    if (index == 4) {
      unawaited(app.loadItems(force: true));
      unawaited(app.loadPosts(force: true));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationTimer?.cancel();
    _conversationTimer?.cancel();
    _presenceTimer?.cancel();
    _dismissNotificationToast();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTab(
        onOpenTab: _selectTab,
        profileDestinationKey: _profileDestinationKey,
        onOpenNotifications: _openNotifications,
      ),
      const MarketTab(),
      BoardTab(
        key: ValueKey(_boardFocusVersion),
        focusPostId: _pendingBoardPostId,
      ),
      const ChatsTab(),
      const ProfileTab(),
    ];
    return Scaffold(
      body: tabs[idx],
      floatingActionButton: switch (idx) {
        0 => AssistantFab(
            key: const ValueKey('home-help'),
            onPressed: () => showHelpCenter(context),
          ),
        1 => FloatingActionButton.extended(
            backgroundColor: kAcc,
            foregroundColor: Colors.white,
            onPressed: () => addItemSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Зар нэмэх'),
          ),
        2 => FloatingActionButton.extended(
            backgroundColor: kAcc,
            foregroundColor: Colors.white,
            onPressed: () => addPostSheet(context),
            icon: const Icon(Icons.edit),
            label: const Text('Нийтлэх'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        _ => null,
      },
      bottomNavigationBar: ListenableBuilder(
        listenable: app,
        builder: (_, __) => LiquidBottomNavBar(
          key: _profileDestinationKey,
          currentIndex: idx,
          items: _baseItems,
          onTap: _selectTab,
          onDrag: _selectTab,
          height: 56,
          iconSize: 20,
          showLabel: true,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          liquidColor: kPri,
          activeIconColor: Colors.white,
          inactiveIconColor: kPri,
          containerColor: Colors.white,
          borderSide: const BorderSide(color: kSoft),
          borderRadius: const BorderRadius.all(Radius.circular(28)),
          labelStyle: const TextStyle(
            color: kPri,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          activeLabelStyle: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
