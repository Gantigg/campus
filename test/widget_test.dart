import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_hub/chat_page.dart' as direct_chat;
import 'package:campus_hub/login.dart';
import 'package:campus_hub/main.dart';
import 'package:campus_hub/models.dart';
import 'package:campus_hub/nuur.dart';
import 'package:campus_hub/password_requirements.dart';
import 'package:campus_hub/password_validation.dart';
import 'package:campus_hub/profile.dart';
import 'package:campus_hub/register.dart';
import 'package:campus_hub/student_profile.dart';
import 'package:campus_hub/zar_chat.dart';

Future<void> _pumpHome(WidgetTester tester, [int milliseconds = 350]) async {
  final duration = Duration(milliseconds: milliseconds);
  await tester.pump(duration);
  await tester.pump(duration);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Saved job ads persist after logging out and back in', () async {
    app.logout();
    app.me = User('Тест', 'STU24009', '', 'Програм хангамж', 1);
    await app.setJobSaved(jobs.first.id, true);

    app.logout();
    app.me = User('Тест', 'STU24009', '', 'Програм хангамж', 1);
    await app.loadSavedJobs();

    expect(app.saved, contains(jobs.first.id));
    app.logout();
  });

  testWidgets('Login screen requires backend credentials', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CampusApp());

    expect(find.byType(SchoolLoginScreen), findsOneWidget);
    expect(find.text('Оюутны код'), findsOneWidget);
    expect(find.text('Демо эрхээр нэвтрэх'), findsNothing);
  });

  testWidgets('Registration screen can be opened from login', (tester) async {
    await tester.pumpWidget(const CampusApp());
    await tester.tap(find.text('Бүртгүүлэх').first);
    await tester.pumpAndSettle();

    expect(find.byType(SchoolRegisterScreen), findsOneWidget);
    expect(find.text('Утасны дугаар'), findsWidgets);
    expect(find.text('Нууц үг давтах'), findsOneWidget);
    expect(find.text('Жишээ: is24d002'), findsOneWidget);
    expect(find.text('БҮРТГҮҮЛЭХ'), findsOneWidget);
  });

  testWidgets('Email verification screen accepts a 6-digit code',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EmailVerificationScreen(
          email: 'student@example.com',
          initialDeliveryFailed: true,
        ),
      ),
    );

    expect(find.text('Имэйлээ баталгаажуулна уу'), findsOneWidget);
    expect(find.textContaining('Эхний код илгээгдсэнгүй'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('email-verification-code')), findsOneWidget);
    expect(find.text('Код дахин илгээх'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('email-verification-code')),
      '123456',
    );
    expect(find.text('123456'), findsOneWidget);
  });

  testWidgets('Closing the post composer keeps its text controller alive',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => addPostSheet(context),
              child: const Text('Open composer'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open composer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Draft post');
    await tester.tap(find.byTooltip('Хаах'));
    await tester.pumpAndSettle();

    expect(find.text('Шинэ нийтлэл'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Successful login after registration opens the home shell', (
    tester,
  ) async {
    addTearDown(app.logout);
    await tester.pumpWidget(const CampusApp());

    await tester.tap(find.text('Бүртгүүлэх').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Нэвтрэх').first);
    await tester.pumpAndSettle();

    expect(find.byType(SchoolLoginScreen), findsOneWidget);

    app.me = User('Тест', 'STU24001', '', 'Програм хангамж', 1);
    app.change();
    await tester.pump();

    expect(find.byType(SchoolLoginScreen), findsNothing);
    expect(find.byType(Shell), findsOneWidget);
    expect(find.text('Сайн уу, Тест! ☀️'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-quick-2')), findsNothing);
    expect(find.byKey(const ValueKey('home-top-menus')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('home-top-menu-Нүүр')));
    await tester.pumpAndSettle();
    expect(find.text('Профайл'), findsWidgets);
    await tester.tap(find.text('Профайл').last);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileTab), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('bottom-nav-2')));
    await tester.pumpAndSettle();
    expect(find.text('Оюутнуудын самбар'), findsOneWidget);
  });

  testWidgets('Home student search filters students and opens their chat', (
    tester,
  ) async {
    addTearDown(app.logout);
    app.me = User('Тест', 'STU24005', '', 'Програм хангамж', 1);
    await tester.pumpWidget(const CampusApp());
    await _pumpHome(tester);

    await tester.tap(find.byKey(const ValueKey('student-search')));
    await _pumpHome(tester);
    await tester.enterText(find.byType(TextField).last, 'Тэмүүжин');
    await tester.pump();

    expect(find.text('Тэмүүжин'), findsNWidgets(2));
    expect(find.text('Номин'), findsNothing);
    await tester.tap(find.text('Тэмүүжин').last);
    await _pumpHome(tester);
    expect(find.text('Тэмүүжин'), findsOneWidget);
    expect(find.text('Мессеж бичих...'), findsOneWidget);
  });

  testWidgets('Home hologram animates and announcements turn automatically',
      (tester) async {
    addTearDown(app.logout);
    app.me = User('Тест', 'STU24007', '', 'Програм хангамж', 1);
    await tester.pumpWidget(const CampusApp());
    await _pumpHome(tester);

    final hologram = find.byKey(const ValueKey('home-background-hologram'));
    expect(hologram, findsOneWidget);
    final pointerGuards = tester.widgetList<IgnorePointer>(
      find.ancestor(of: hologram, matching: find.byType(IgnorePointer)),
    );
    expect(pointerGuards.any((guard) => guard.ignoring), isTrue);
    final firstFrame = tester.widget<CustomPaint>(hologram).painter;
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester.widget<CustomPaint>(hologram).painter,
      isNot(same(firstFrame)),
    );

    expect(find.text('MOVIE CLUB — шинэ элсэлт'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 1));
    final pageTurn = find.byKey(
      const ValueKey('home-announcement-page-turn-1'),
    );
    expect(tester.widget<Transform>(pageTurn).transform.storage[2].abs(),
        greaterThan(0.5));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(tester.widget<Transform>(pageTurn).transform.storage[2].abs(),
        lessThan(0.01));
    expect(find.text('Эрдэм шинжилгээний хурал XII'), findsOneWidget);
  });

  testWidgets('Chat tab can search for a student and start a conversation',
      (tester) async {
    addTearDown(app.logout);
    app.me = User('Тест', 'STU24006', '', 'Програм хангамж', 1);
    await tester.pumpWidget(const CampusApp());
    await _pumpHome(tester);

    await tester.tap(find.text('Чат'));
    await _pumpHome(tester);
    expect(find.byKey(const ValueKey('chat-student-search')), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('chat-student-search')),
        matching: find.byType(TextField),
      ),
      'Тэмүүжин',
    );
    await tester.pump();

    expect(find.text('Тэмүүжин'), findsNWidgets(2));
    expect(find.text('Номин'), findsNothing);
    await tester.tap(find.text('Тэмүүжин').last);
    await _pumpHome(tester);
    expect(find.text('Мессеж бичих...'), findsOneWidget);
  });

  testWidgets('Chat tab displays conversations loaded from the server',
      (tester) async {
    addTearDown(app.logout);
    app.me = User('Тест', 'STU24009', '', 'Програм хангамж', 1);
    app.chats.clear();
    app.chatThreads
      ..clear()
      ..add(
        ChatThread(
          User('Нөгөө оюутан', 'STU24010', '', 'Мэдээллийн систем', 2),
          'Өмнөх мессеж',
          DateTime(2026, 12, 8),
        ),
      );

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ChatsTab())),
    );

    expect(find.text('Нөгөө оюутан'), findsOneWidget);
    expect(find.text('Өмнөх мессеж'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-list-christmas-lottie')),
      findsOneWidget,
    );
  });

  testWidgets('Direct chat renders stored messages and compose input',
      (tester) async {
    addTearDown(app.logout);
    final other = User('Нөгөө оюутан', 'STU24011', '', 'Мэдээллийн систем', 2)
      ..isOnline = true;
    app.me = User('Тест', 'STU24009', '', 'Програм хангамж', 1);
    app.chats[other.code] = [
      Msg(true, 'Сайн уу', DateTime(2026, 12, 14, 9, 15)),
      Msg(false, 'Сайн байна уу', DateTime(2026, 12, 14, 9, 16)),
    ];

    await tester.pumpWidget(
      MaterialApp(home: direct_chat.ChatPage(other)),
    );
    await tester.pump();

    expect(find.text('Нөгөө оюутан'), findsOneWidget);
    expect(find.text('Идэвхтэй'), findsOneWidget);
    expect(find.text('Сайн уу'), findsOneWidget);
    expect(find.text('Сайн байна уу'), findsOneWidget);
    expect(find.text('09:15'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-santa-lottie')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-santa-size')), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
  });

  testWidgets('Marketplace, board, and chat share the Lottie banner',
      (tester) async {
    for (final screen in [
      const MarketTab(),
      const BoardTab(),
      const ChatsTab(),
    ]) {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: screen)),
      );
      expect(
        find.byKey(const ValueKey('snowfall-banner-lottie')),
        findsOneWidget,
      );
      await tester.pump();
    }
  });

  testWidgets('AI assistant does not show tuition data', (tester) async {
    addTearDown(app.logout);
    app.me = User('Тест', 'STU24008', '', 'Програм хангамж', 1);
    await tester.pumpWidget(const CampusApp());
    await _pumpHome(tester);

    expect(
        find.byKey(const ValueKey('mandakh-white-logo-home')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('home-help')));
    await _pumpHome(tester);

    expect(find.text('Миний төлбөрийн үлдэгдэл хэд вэ?'), findsNothing);
    await tester.enterText(
      find.byType(TextField).last,
      'Миний төлбөрийн үлдэгдэл хэд вэ?',
    );
    await tester.tap(find.byTooltip('Илгээх'));
    await _pumpHome(tester);

    expect(find.textContaining('харуулахгүй'), findsOneWidget);
    final assistantReply = find.byKey(const ValueKey('assistant-message-2'));
    expect(
      find.descendant(
        of: assistantReply,
        matching: find.textContaining('₮'),
      ),
      findsNothing,
    );
  });

  testWidgets('Home displays events and accepts a club application', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() {
      app.homeJobFilter = 'Бүгд';
      app.logout();
    });
    app.me = User('Тест', 'STU24002', '', 'Програм хангамж', 1);
    await tester.pumpWidget(const CampusApp());
    await _pumpHome(tester);

    expect(find.text('Хичээлийн материал'), findsNothing);
    expect(find.text('Асуултаа асууж, чиглүүлэг аваарай'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('home-help')));
    await _pumpHome(tester);
    expect(find.text('AI туслах'), findsOneWidget);
    await tester.ensureVisible(find.text('Клубт яаж нэгдэх вэ?'));
    await tester.tap(find.text('Клубт яаж нэгдэх вэ?'));
    await _pumpHome(tester);
    expect(
      find.textContaining('Клубын карт дээрх “Бүртгүүлэх”'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Хаах'));
    await _pumpHome(tester);

    expect(find.text('ӨДРИЙН ЗӨВЛӨМЖ'), findsOneWidget);
    expect(find.text('25 минутын төвлөрөл'), findsOneWidget);
    expect(find.text('Дараагийнх →'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('campus-tip-dot-1')));
    await _pumpHome(tester);
    expect(find.text('Өөрийгөө шалгаж давт'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ажил, дадлагын зар 💼'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('home-job-filter-Цагийн ажил')));
    await _pumpHome(tester);
    expect(find.text('Хагас цагийн сургалтын туслах'), findsOneWidget);
    expect(find.text('Вэб хөгжүүлэгчийн дадлага'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('home-job-filter-Бүгд')));
    await _pumpHome(tester);

    await tester.scrollUntilVisible(
      find.text('Эвент, тэмцээн'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    final competitions = find.byKey(
      const ValueKey('home-competition-carousel'),
    );
    await tester.ensureVisible(competitions);
    await _pumpHome(tester);
    expect(find.text('Статик вебийн тэмцээн'), findsOneWidget);
    expect(find.text('Campus Code Sprint'), findsNothing);
    await tester.tap(find.text('Статик вебийн тэмцээн'));
    await _pumpHome(tester);
    final competitionDialog = find.byKey(
      const ValueKey('competition-details-dialog'),
    );
    expect(competitionDialog, findsOneWidget);
    expect(
      find.descendant(
        of: competitionDialog,
        matching:
            find.text('HTML, CSS ашиглан статик веб хуудас бүтээх тэмцээн.'),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('competition-details-close')),
    );
    await _pumpHome(tester);
    await tester.drag(competitions, const Offset(-520, 0));
    await _pumpHome(tester);
    expect(find.text('Математик логик'), findsOneWidget);
    await tester.drag(competitions, const Offset(-520, 0));
    await _pumpHome(tester);
    expect(find.text('Компьютер хэрэглээний тэмцээн'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sandbox Club'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    final clubCard = find.text('Sandbox Club').first;
    await tester.ensureVisible(clubCard);
    await _pumpHome(tester);
    expect(find.text('Туршилт, шинэ санаа'), findsOneWidget);
    final backdropsBefore = find.byType(BackdropFilter).evaluate().length;
    await tester.tap(clubCard);
    await _pumpHome(tester);

    expect(find.text('Клубын дэлгэрэнгүй'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNWidgets(backdropsBefore + 1));
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.widgetWithText(FilledButton, 'Бүртгүүлэх'),
      ),
    );
    await _pumpHome(tester);

    expect(find.text('Sandbox Club-т бүртгүүлэх'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('club-application-name')),
          )
          .controller!
          .text,
      'Тест',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('club-application-code')),
          )
          .controller!
          .text,
      'STU24002',
    );
    await tester.tap(find.byKey(const ValueKey('club-application-submit')));
    await _pumpHome(tester);
    expect(find.text('Хүсэлт илгээгдлээ'), findsOneWidget);
    expect(app.hasClubApplication('sandbox'), isTrue);
    await tester.tap(find.text('Ойлголоо'));
    await _pumpHome(tester);
    final detailRequestButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('club-register-detail-sandbox')),
    );
    expect(detailRequestButton.onPressed, isNull);
    final carouselRequestButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('club-register-card-sandbox')),
    );
    expect(carouselRequestButton.onPressed, isNull);
    expect(find.text('Хүсэлт илгээсэн'), findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.close));
    await _pumpHome(tester);
    expect(find.byType(BackdropFilter), findsNWidgets(backdropsBefore));
  });

  testWidgets('Home job favorites appear in profile and theme can be toggled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() {
      app.saved.clear();
      app.darkMode.value = false;
      app.logout();
    });
    app.saved.clear();
    app.darkMode.value = false;
    app.me = User('Тест', 'STU24003', '', 'Програм хангамж', 1);
    await tester.pumpWidget(const CampusApp());
    await _pumpHome(tester);
    expect(
      find.byKey(const ValueKey('home-study-object-layer')),
      findsOneWidget,
    );

    await tester.tap(find.text('Профайл').last);
    await tester.pumpAndSettle();
    final quoteIndex = app.quoteIdx % quotes.length;
    await tester.pump(const Duration(seconds: 5));
    expect(app.quoteIdx % quotes.length, (quoteIndex + 1) % quotes.length);
    expect(
      find.byKey(ValueKey('profile-quote-${(quoteIndex + 1) % quotes.length}')),
      findsOneWidget,
    );
    final profileMenu = find.byIcon(Icons.menu_rounded);
    await tester.tap(profileMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-theme-menu-item')));
    await _pumpHome(tester);
    expect(app.isDarkMode, isTrue);
    expect(appSurfaceColor, const Color(0xFF291B22));

    await tester.tap(find.byIcon(Icons.home_outlined));
    await _pumpHome(tester);
    final darkTipCard = tester.widget<Container>(
      find.byKey(const ValueKey('campus-tip-card')),
    );
    expect(
      (darkTipCard.decoration! as BoxDecoration).gradient!.colors.first,
      const Color(0xFF321B25),
    );

    await tester.tap(find.byKey(const ValueKey('home-help')));
    await _pumpHome(tester);
    final helpSurface = tester.widget<Container>(
      find.byKey(const ValueKey('help-center-surface')),
    );
    expect(
      (helpSurface.decoration! as BoxDecoration).color,
      appRaisedSurfaceColor,
    );
    final helpTitle = tester.widget<Text>(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('AI туслах'),
      ),
    );
    expect(helpTitle.style!.color, appTextColor);
    final helpQuestion = tester.widget<Text>(
      find.text('Нэвтрэхэд асуудал гарвал яах вэ?'),
    );
    expect(helpQuestion.data, 'Нэвтрэхэд асуудал гарвал яах вэ?');
    expect(
      Theme.of(tester.element(find.text('Нэвтрэхэд асуудал гарвал яах вэ?')))
          .brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('Нэвтрэхэд асуудал гарвал яах вэ?').first);
    await _pumpHome(tester);
    expect(
      find.byKey(const ValueKey('assistant-back-to-topics')),
      findsOneWidget,
    );
    expect(
      find.textContaining('Интернет холболтоо шалгаад'),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('assistant-back-to-topics')),
    );
    await _pumpHome(tester);
    expect(
      find.byKey(const ValueKey('assistant-back-to-topics')),
      findsNothing,
    );
    expect(
      find.text('Клубт яаж нэгдэх вэ?'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Хаах'));
    await _pumpHome(tester);

    final heroLayer = find.byKey(const ValueKey('home-study-object-layer'));
    final studyObjectPaint = find
        .descendant(of: heroLayer, matching: find.byType(CustomPaint))
        .first;
    final positionBeforeDrag = tester.widget<CustomPaint>(studyObjectPaint).key;
    final dragListener = find.byKey(
      const ValueKey('home-study-object-drag-listener'),
    );
    final listenerTopLeft = tester.getTopLeft(dragListener);
    final listenerSize = tester.getSize(dragListener);
    final dragStart = listenerTopLeft +
        Offset(
          0.96 * (listenerSize.width - 84) + 42,
          0.88 * (listenerSize.height - 56) + 28,
        );
    await tester.dragFrom(dragStart, const Offset(-35, 0));
    await _pumpHome(tester);
    expect(
      tester.widget<CustomPaint>(studyObjectPaint).key,
      isNot(positionBeforeDrag),
    );

    await tester.tap(find.text('Профайл').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-theme-menu-item')));
    await _pumpHome(tester);
    expect(app.isDarkMode, isFalse);
    await tester.tap(find.byIcon(Icons.home_outlined));
    await _pumpHome(tester);
    await tester.tap(find.byKey(const ValueKey('home-profile-avatar')));
    await tester.pumpAndSettle();
    expect(find.text('Тест').first, findsOneWidget);
    await tester.tap(find.byIcon(Icons.home_outlined));
    await _pumpHome(tester);

    await tester.scrollUntilVisible(
      find.text('Ажил, дадлагын зар 💼'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    final favoriteButton = find.byKey(const ValueKey('job-favorite-0'));
    await tester.tap(favoriteButton);
    await tester.pump();
    expect(app.saved, contains(jobs[0].id));
    await tester.pump(const Duration(milliseconds: 100));
    final heartScale = tester.widget<AnimatedScale>(
      find.descendant(
        of: favoriteButton,
        matching: find.byKey(const ValueKey('job-favorite-scale')),
      ),
    );
    expect(heartScale.scale, greaterThan(1.5));
    await _pumpHome(tester, 700);

    await tester.tap(find.text('Профайл').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile-saved-label')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('profile-saved-label')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(jobs[0].title),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(jobs[0].title), findsOneWidget);
  });

  testWidgets('Home job cards open a styled detail sheet', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(app.logout);
    app.me = User('Тест', 'STU24004', '', 'Програм хангамж', 1);
    await tester.pumpWidget(const CampusApp());
    await _pumpHome(tester);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home-job-card-0')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    final jobImage = find.byKey(const ValueKey('home-job-image-0'));
    expect(tester.getSize(jobImage).height, greaterThan(180));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-job-card-0')),
        matching: find.byType(ImageFiltered),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('home-job-card-0')));
    await _pumpHome(tester);

    final detailsSheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: detailsSheet, matching: find.text(jobs[0].title)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: detailsSheet, matching: find.text(jobs[0].pay)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: detailsSheet, matching: find.text('Дадлага')),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Хаах'));
    await _pumpHome(tester);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Tapping a board author opens their profile', (tester) async {
    addTearDown(app.logout);
    final author = User('Тэмүүжин', 'STU24002', '', 'Мэдээллийн систем', 3);
    final post = Post(
      author,
      'Алгоритмын шалгалтын материал хэнд байна?',
      null,
      null,
      'Материал',
    );
    app.posts.insert(0, post);
    addTearDown(() => app.posts.remove(post));
    app.me = User('Тест', 'STU24001', '', 'Програм хангамж', 1);
    await tester.pumpWidget(const CampusApp());

    await tester.tap(find.text('Самбар').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тэмүүжин').first);
    await tester.pumpAndSettle();

    expect(find.text('Оюутны профайл'), findsOneWidget);
    expect(
      find.text('Алгоритмын шалгалтын материал хэнд байна?'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(ValueKey('board-author-${post.hashCode}')),
        matching: find.byType(CircleAvatar),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Оюутны профайл'), findsOneWidget);
  });

  testWidgets('Board likes and comments update the post model', (tester) async {
    addTearDown(app.logout);
    final post = Post(
      User('Нийтлэл эзэмшигч', 'STU24002', '', 'Мэдээллийн систем', 3),
      'Сэтгэгдэл, like тест',
      null,
      null,
      'Асуулт',
    )..likeCount = 5;
    app.me = User('Тест', 'STU24001', '', 'Програм хангамж', 1);
    app.posts.add(post);
    app.postsLoaded = true;
    addTearDown(() => app.posts.remove(post));

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BoardTab())),
    );
    await tester.pumpAndSettle();

    final likeButton = find.byKey(
      ValueKey('board-post-like-${post.hashCode}'),
    );
    await tester.tap(likeButton);
    await tester.pumpAndSettle();

    expect(post.likedByMe, isTrue);
    expect(post.likeCount, 6);
    expect(find.descendant(of: likeButton, matching: find.text('6')),
        findsOneWidget);

    await tester.tap(
      find.byKey(ValueKey('board-post-comment-${post.hashCode}')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Баярлалаа');
    await tester.tap(find.text('Илгээх'));
    await tester.pumpAndSettle();

    expect(post.comments.single.$2, 'Баярлалаа');
  });

  testWidgets('Board posts display their uploaded image', (tester) async {
    addTearDown(app.logout);
    final post = Post(
      User('Зурагтай оюутан', 'STU24010', '', 'Програм хангамж', 1),
      'Зурагтай нийтлэл',
      null,
      'http://127.0.0.1:8000/media/posts/post.png',
      'Материал',
      901,
    );
    app.me = User('Тест', 'STU24001', '', 'Програм хангамж', 1);
    app.posts
      ..clear()
      ..add(post);
    app.postsLoaded = true;

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BoardTab())),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('board-post-image-901')),
      findsOneWidget,
    );
  });

  testWidgets('Tapping a marketplace seller opens their profile', (
    tester,
  ) async {
    final owner = User('Зарын эзэн', 'remote-Зарын эзэн', '', '', 1);
    final item = Item(
      'Тестийн ном',
      '',
      '5,000₮',
      '',
      Kind.sell,
      owner,
      null,
      ItemCategory.books,
    );
    app.items.add(item);
    addTearDown(() => app.items.remove(item));

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(body: itemCard(context, item)),
        ),
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(ValueKey('market-owner-${item.hashCode}')),
        matching: find.byType(CircleAvatar),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Оюутны профайл'), findsOneWidget);
    expect(find.text('Зарын эзэн'), findsOneWidget);
    expect(find.text('Тестийн ном'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(ValueKey('market-owner-${item.hashCode}')),
        matching: find.text('Зарын эзэн'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Оюутны профайл'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тестийн ном').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Зарын эзэн').last);
    await tester.pumpAndSettle();
    expect(find.text('Оюутны профайл'), findsOneWidget);
  });

  testWidgets('Registered students have a clear chat action on their profile', (
    tester,
  ) async {
    addTearDown(app.logout);
    final me = User('Миний нэр', 'STU24001', '', 'Програм хангамж', 1);
    final other = User('Өөр оюутан', 'STU24002', '', 'Мэдээллийн систем', 2);
    app.me = me;

    await tester.pumpWidget(MaterialApp(home: StudentProfilePage(user: other)));

    expect(find.text('Холбогдох'), findsOneWidget);
    expect(
      find.text('Тухайн оюутантай хувийн чатаар ярилцаарай.'),
      findsOneWidget,
    );
    expect(find.text('Чат бичих'), findsOneWidget);
  });

  testWidgets('Profile displays own posts and saved listings', (tester) async {
    addTearDown(app.logout);
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final me = User('Миний нэр', 'STU24001', '', 'Програм хангамж', 1);
    final seller = User('Зарын эзэн', 'STU24002', '', 'Мэдээллийн систем', 2);
    final item = Item(
      'Хадгалсан ном',
      '',
      '5,000₮',
      '',
      Kind.sell,
      seller,
      null,
      ItemCategory.books,
      null,
      101,
    )..isFavorite = true;
    app.me = me;
    app.items.add(item);
    app.favs.add(item);
    app.saved.add(jobs[0].id);
    app.posts.add(
      Post(me, 'Миний хадгалсан нийтлэл', null, null, 'Асуулт', 202),
    );

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProfileTab())),
    );
    expect(
      find.byKey(const ValueKey('mandakh-white-logo-profile')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('profile-santa-lottie')),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('profile-santa-size'))).width,
      168,
    );
    for (final key in [
      'profile-stat-mine',
      'profile-stat-saved',
      'profile-stat-posts',
    ]) {
      expect(find.byKey(ValueKey(key)), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile-posts-label')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('profile-posts-label')));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Миний хадгалсан нийтлэл'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Миний хадгалсан нийтлэл'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile-section-search')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('profile-section-search')),
        matching: find.byType(TextField),
      ),
      'байхгүй нийтлэл',
    );
    await tester.pump();
    expect(find.text('Хайлтаар нийтлэл олдсонгүй'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile-saved-label')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('profile-saved-label')));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Вэб хөгжүүлэгчийн дадлага'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Вэб хөгжүүлэгчийн дадлага'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('profile-remove-saved-job-0')),
    );
    await tester.pumpAndSettle();
    expect(app.saved, isEmpty);

    await tester.scrollUntilVisible(
      find.text('Хадгалсан ном'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Хадгалсан ном'), findsOneWidget);
  });
}
