import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'chat_page.dart' as direct_chat;
import 'models.dart';
import 'student_profile.dart';

const _homeAnnouncements = <(String, String, String)>[
  ('🎬', 'MOVIE CLUB — шинэ элсэлт', 'Баасан бүр 18:00'),
  ('🎓', 'Эрдэм шинжилгээний хурал XII', '11-р сарын 30 хүртэл'),
  ('🏀', 'Сагсан бөмбөгийн лиг', 'Спорт заалд бүртгүүлнэ'),
];
const _homeJobFilters = ['Бүгд', 'Дадлага', 'Цагийн ажил', 'Контент'];

Widget _homeHeaderTag(IconData icon, String label) => Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label.isEmpty ? 'Оюутан' : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

void _showHomeInfo(BuildContext context, String heading, String message) {
  unawaited(
    _showWithBlur<void>(
      context,
      () => showDialog<void>(
        context: context,
        useRootNavigator: true,
        barrierColor: Colors.transparent,
        builder: (context) => AlertDialog(
          title: Text(heading),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Хаах'),
            ),
          ],
        ),
      ),
    ),
  );
}

void _showCompetitionDetails(
  BuildContext context,
  (String, String, String, String) event,
) {
  unawaited(
    _showWithBlur<void>(
      context,
      () => showDialog<void>(
        context: context,
        useRootNavigator: true,
        barrierColor: Colors.transparent,
        builder: (dialogContext) {
          final accent = app.isDarkMode ? const Color(0xFFE0A0B2) : kPri;
          return Dialog(
            key: const ValueKey('competition-details-dialog'),
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [appSurfaceColor, appRaisedSurfaceColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: accent.withValues(alpha: 0.18)),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.16),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Text(
                            event.$1,
                            style: const TextStyle(fontSize: 30),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'ТЭМЦЭЭН',
                            style: TextStyle(
                              color: accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton.filledTonal(
                          key: const ValueKey('competition-details-close'),
                          tooltip: 'Хаах',
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      event.$2,
                      key: const ValueKey('competition-details-title'),
                      style: TextStyle(
                        color: appTextColor,
                        fontSize: 23,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: appSoftColor.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: accent,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              event.$3,
                              style: TextStyle(
                                color: appTextColor,
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          color: accent,
                          size: 18,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          event.$4,
                          style: TextStyle(
                            color: appMutedTextColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text(
                          'Ойлголоо',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

void _showJobDetails(BuildContext context, Job job) {
  unawaited(
    _showWithBlur<void>(
      context,
      () => showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.transparent,
        builder: (sheetContext) => SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: appSurfaceColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        job.emoji,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: appSoftColor,
                          child: const Center(
                            child: Icon(Icons.work_rounded, size: 52),
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.18),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.54),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        bottom: 18,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: appAccentColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            job.category,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        top: 12,
                        child: IconButton.filledTonal(
                          tooltip: 'Хаах',
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        job.title,
                        style: TextStyle(
                          color: appTextColor,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.business_rounded,
                              size: 17, color: appMutedTextColor),
                          const SizedBox(width: 7),
                          Text(job.company,
                              style: TextStyle(color: appMutedTextColor)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: appSoftColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.payments_rounded, color: appAccentColor),
                            const SizedBox(width: 10),
                            Text(
                              job.pay,
                              style: TextStyle(
                                color: appAccentColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Оюутнуудад зориулсан ${job.category.toLowerCase()} '
                        'боломж. Дэлгэрэнгүй мэдээллийг ажил олгогчоос лавлана уу.',
                        style: TextStyle(
                          color: appMutedTextColor,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          style: FilledButton.styleFrom(
                            backgroundColor: appAccentColor,
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: const Text('Хаах'),
                        ),
                      ),
                    ],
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

void showHelpCenter(BuildContext context) {
  unawaited(
    _showWithBlur<void>(
      context,
      () => showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.transparent,
        builder: (context) => SafeArea(
          top: false,
          child: Container(
            key: const ValueKey('help-center-surface'),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.78,
            ),
            height: MediaQuery.sizeOf(context).height * 0.72,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: appRaisedSurfaceColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border.all(
                color: appAccentColor.withValues(alpha: 0.18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withValues(alpha: app.isDarkMode ? 0.4 : 0.12),
                  blurRadius: 28,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: appAccentColor.withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8D1538), Color(0xFFD66C88)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI туслах',
                            style: TextStyle(
                              color: appTextColor,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Чиглүүлэгтэй · хурдан хариулт',
                            style: TextStyle(
                              color: appMutedTextColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Хаах',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Expanded(child: _GuidedAssistantChat()),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _GuidedAssistantChat extends StatefulWidget {
  const _GuidedAssistantChat();

  @override
  State<_GuidedAssistantChat> createState() => _GuidedAssistantChatState();
}

class _GuidedAssistantChatState extends State<_GuidedAssistantChat> {
  static const _welcomeMessage =
      'Сайн уу! Юу хэрэгтэй байгааг сонгоорой. Би алхам алхмаар тусалъя.';
  static const _prompts = [
    'Нэвтрэхэд асуудал гарвал яах вэ?',
    'Клубт яаж нэгдэх вэ?',
    'Төлбөрийн мэдээлэл хаана байна?',
  ];

  final _messages = <(bool, String)>[
    (false, _welcomeMessage),
  ];
  final _input = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _answerFor(String question) {
    final normalized = question.toLowerCase();
    if (normalized.contains('нэвтр') || normalized.contains('нууц үг')) {
      return 'Интернет холболтоо шалгаад сургуулийн эрхээрээ дахин нэвтэрч үзээрэй. '
          'Асуудал хэвээр байвал нууц үг сэргээх хэсгийг ашиглах эсвэл сургуулийн системийн админтай холбогдоно уу.';
    }
    if (normalized.contains('клуб')) {
      return 'Клубын карт дээрх “Бүртгүүлэх” товчийг дарна. '
          'Карт дээр дарж клубын дэлгэрэнгүй мэдээллийг үзээрэй.';
    }
    if (normalized.contains('төлбөр') ||
        normalized.contains('санхүү') ||
        normalized.contains('сургалтын төлбөр')) {
      return 'Төлбөрийн мэдээллийг энд харуулахгүй. '
          'Бодит дүнг баталгаажуулах боломжгүй. '
          'Сургуулийн албан ёсны санхүүгийн алба эсвэл системийн мэдээллээс шалгаарай.';
    }
    return 'Энэ асуултад одоогоор бэлэн чиглүүлэг алга. Доорх сэдвүүдээс сонгох эсвэл '
        'нэвтрэх, клуб, төлбөрийн талаар асуугаарай.';
  }

  void _send(String text) {
    final question = text.trim();
    if (question.isEmpty) return;
    setState(() {
      _messages
        ..add((true, question))
        ..add((false, _answerFor(question)));
    });
    _input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _backToTopics() {
    setState(() {
      _messages
        ..clear()
        ..add((false, _welcomeMessage));
    });
    _input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          if (_messages.length > 1)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('assistant-back-to-topics'),
                onPressed: _backToTopics,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Буцах'),
              ),
            ),
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 4),
              children: [
                for (var index = 0; index < _messages.length; index++)
                  _AssistantMessage(
                    isUser: _messages[index].$1,
                    text: _messages[index].$2,
                    key: ValueKey('assistant-message-$index'),
                  ),
                if (_messages.length == 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final prompt in _prompts)
                          ActionChip(
                            label: Text(prompt),
                            onPressed: () => _send(prompt),
                            labelStyle: TextStyle(
                              color: appTextColor,
                              fontSize: 12,
                            ),
                            backgroundColor: appRaisedSurfaceColor,
                            side: BorderSide(
                              color: appAccentColor.withValues(alpha: 0.28),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _send,
                  decoration: InputDecoration(
                    hintText: 'Асуултаа бичээрэй...',
                    filled: true,
                    fillColor: appRaisedSurfaceColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Илгээх',
                onPressed: () => _send(_input.text),
                style: IconButton.styleFrom(backgroundColor: appAccentColor),
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ],
      );
}

class _AssistantMessage extends StatelessWidget {
  const _AssistantMessage({
    required this.isUser,
    required this.text,
    super.key,
  });

  final bool isUser;
  final String text;

  @override
  Widget build(BuildContext context) => Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.72,
          ),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isUser ? appAccentColor : appRaisedSurfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: isUser
                ? null
                : Border.all(color: appAccentColor.withValues(alpha: 0.18)),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isUser ? Colors.white : appTextColor,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      );
}

class AssistantFab extends StatefulWidget {
  const AssistantFab({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  State<AssistantFab> createState() => _AssistantFabState();
}

class _AssistantFabState extends State<AssistantFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: Tween<double>(begin: 0.86, end: 1).animate(
          CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
        ),
        child: FloatingActionButton.small(
          heroTag: 'assistant-help-fab',
          tooltip: 'AI туслах',
          backgroundColor: appAccentColor,
          foregroundColor: Colors.white,
          onPressed: widget.onPressed,
          child: const Icon(Icons.smart_toy_rounded),
        ),
      );
}

void _showStudentSearch(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _StudentSearchSheet(),
  );
}

class _StudentSearchSheet extends StatefulWidget {
  const _StudentSearchSheet();

  @override
  State<_StudentSearchSheet> createState() => _StudentSearchSheetState();
}

class _StudentSearchSheetState extends State<_StudentSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final students = app.users.values.where((student) {
      if (student == app.me) return false;
      final query = _query.toLowerCase().trim();
      return query.isEmpty ||
          student.name.toLowerCase().contains(query) ||
          student.code.toLowerCase().contains(query) ||
          student.faculty.toLowerCase().contains(query);
    }).toList()
      ..sort((first, second) => first.name.compareTo(second.name));

    return SafeArea(
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.72,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: BoxDecoration(
          color: appRaisedSurfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: appAccentColor.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Оюутан хайх',
                    style: TextStyle(
                      color: appTextColor,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Хаах',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            TextField(
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Нэр, оюутны код, мэргэжлээр хайх',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: appSurfaceColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: students.isEmpty
                  ? Center(
                      child: Text(
                        'Оюутан олдсонгүй',
                        style: TextStyle(color: appMutedTextColor),
                      ),
                    )
                  : ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final student = students[index];
                        return Material(
                          color: Colors.transparent,
                          child: ListTile(
                            leading: avatar(student),
                            title: Text(
                              student.name,
                              style: TextStyle(
                                color: appTextColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${student.faculty} · ${student.code}',
                              style: TextStyle(color: appMutedTextColor),
                            ),
                            trailing: const Icon(Icons.chat_bubble_outline),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => direct_chat.ChatPage(student),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<T?> _showWithBlur<T>(
  BuildContext context,
  Future<T?> Function() openModal,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final blurRoute = PageRouteBuilder<void>(
    opaque: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) =>
        const _BlurredBackdrop(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
  unawaited(navigator.push<void>(blurRoute));
  try {
    return await openModal();
  } finally {
    if (blurRoute.isActive) {
      navigator.removeRoute(blurRoute);
    }
  }
}

class _BlurredBackdrop extends StatelessWidget {
  const _BlurredBackdrop();

  @override
  Widget build(BuildContext context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
        child: SizedBox.expand(
          child: ColoredBox(color: kInk.withValues(alpha: 0.18)),
        ),
      );
}

void _showClubDetails(
  BuildContext context,
  (String, String, String, String) club,
) {
  unawaited(
    _showWithBlur<void>(
      context,
      () => showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.transparent,
        builder: (_) => ListenableBuilder(
          listenable: app,
          builder: (detailContext, _) {
            final hasApplied = app.hasClubApplication(club.$1);
            return SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                decoration: BoxDecoration(
                  color: appSurfaceColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: appSoftColor,
                          child: Text(
                            club.$2,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                club.$3,
                                style: TextStyle(
                                  color: appTextColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Клубын дэлгэрэнгүй',
                                style: TextStyle(color: appMutedTextColor),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(detailContext),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      club.$4,
                      style: const TextStyle(fontSize: 15, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      hasApplied
                          ? 'Та энэ клубт хүсэлтээ илгээсэн байна.'
                          : 'Элсэх хүсэлт гаргахын тулд бүртгүүлэх товчийг дарна уу.',
                      style: TextStyle(color: appMutedTextColor, fontSize: 12),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: ValueKey('club-register-detail-${club.$1}'),
                        style: FilledButton.styleFrom(
                          backgroundColor: hasApplied ? kDeep : kPri,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: hasApplied
                            ? null
                            : () => _showClubRegistration(detailContext, club),
                        icon: Icon(
                          hasApplied ? Icons.check_rounded : Icons.group_add,
                        ),
                        label: Text(
                          hasApplied ? 'Хүсэлт илгээсэн' : 'Бүртгүүлэх',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

Future<void> _showClubRegistration(
  BuildContext context,
  (String, String, String, String) club,
) async {
  if (app.hasClubApplication(club.$1)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Та энэ клубт хүсэлтээ аль хэдийн илгээсэн.')),
    );
    return;
  }

  final submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ClubRegistrationSheet(club: club),
  );
  if (submitted != true || !context.mounted) return;
  try {
    if (!app.submitClubApplication(club.$1)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Та энэ клубт хүсэлтээ аль хэдийн илгээсэн.'),
        ),
      );
      return;
    }
  } on Exception catch (error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$error')),
    );
    return;
  }

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
        decoration: BoxDecoration(
          color: appSurfaceColor,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: kInk.withValues(alpha: 0.18),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: kPri.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: kPri,
                size: 46,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Хүсэлт илгээгдлээ',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: appTextColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${club.$3}-т бүртгүүлэх хүсэлтээ нэг удаа илгээлээ.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: appMutedTextColor,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kSoft.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: kPri, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Төлөв энэ нэвтрэлтийн сессэд хадгалагдана. '
                      'Аппыг дахин нээхэд арилж, серверт хадгалагдахгүй.',
                      style: TextStyle(fontSize: 12, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: kPri,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Ойлголоо'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ClubRegistrationSheet extends StatefulWidget {
  const _ClubRegistrationSheet({required this.club});

  final (String, String, String, String) club;

  @override
  State<_ClubRegistrationSheet> createState() => _ClubRegistrationSheetState();
}

class _ClubRegistrationSheetState extends State<_ClubRegistrationSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: app.me?.name ?? '');
  late final _codeController = TextEditingController(text: app.me?.code ?? '');
  late final _departmentController =
      TextEditingController(text: app.me?.faculty ?? '');
  late final _courseController = TextEditingController(
      text: app.me == null ? '' : '${app.me!.year}-р курс');

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _departmentController.dispose();
    _courseController.dispose();
    super.dispose();
  }

  String? _requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Заавал бөглөнө үү';
    }
    return null;
  }

  InputDecoration _inputDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: kPri, size: 20),
        filled: true,
        fillColor: appSoftColor.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: kPri.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: kPri, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      );

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .9,
            ),
            decoration: BoxDecoration(
              color: appSurfaceColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: appMutedTextColor.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: kPri.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.club.$2,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.club.$3}-т бүртгүүлэх',
                              style: TextStyle(
                                color: appTextColor,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Оюутны мэдээллээ шалгана уу',
                              style: TextStyle(
                                color: appMutedTextColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Хаах',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: kPri.withValues(alpha: 0.1)),
                Flexible(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                      children: [
                        Row(
                          children: [
                            Text(
                              'Оюутны мэдээлэл',
                              style: TextStyle(
                                color: appTextColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.edit_note_rounded,
                              color: appMutedTextColor,
                              size: 18,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('club-application-name'),
                          controller: _nameController,
                          decoration:
                              _inputDecoration('Оюутны нэр', Icons.person),
                          textCapitalization: TextCapitalization.words,
                          validator: _requiredField,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('club-application-code'),
                          controller: _codeController,
                          decoration: _inputDecoration(
                            'Оюутны код',
                            Icons.badge_outlined,
                          ),
                          textCapitalization: TextCapitalization.characters,
                          validator: _requiredField,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _departmentController,
                          decoration: _inputDecoration(
                            'Сургууль / тэнхим',
                            Icons.school_outlined,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _courseController,
                          decoration: _inputDecoration(
                            'Курс',
                            Icons.class_outlined,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: kSoft.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: kPri,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Нэг сессэд нэг клубт нэг удаа хүсэлт илгээх боломжтой.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('club-application-submit'),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          Navigator.pop(context, true);
                        }
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        backgroundColor: kPri,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.send_rounded, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Хүсэлт илгээх',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _AnimatedHomeAvatar extends StatelessWidget {
  const _AnimatedHomeAvatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.72, end: 1),
        duration: const Duration(milliseconds: 850),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateY((1 - scale) * 0.7)
            ..scaleByDouble(scale, scale, scale, 1),
          child: child,
        ),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE0A0B2),
                Color(0xFFA34C68),
                Color(0xFF8D1538),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8D1538).withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.35),
                blurRadius: 5,
                offset: const Offset(-2, -2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
}

class _ClubCarousel extends StatefulWidget {
  const _ClubCarousel({required this.clubs});

  final List<(String, String, String, String)> clubs;

  @override
  State<_ClubCarousel> createState() => _ClubCarouselState();
}

class _ClubCarouselState extends State<_ClubCarousel> {
  late final PageController _controller;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.92);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          SizedBox(
            height: 194,
            child: PageView.builder(
              controller: _controller,
              clipBehavior: Clip.none,
              itemCount: widget.clubs.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) {
                final club = widget.clubs[index];
                final hasApplied = app.hasClubApplication(club.$1);
                final accent = app.isDarkMode ? const Color(0xFFE0A0B2) : kPri;
                final surface = appSoftColor;
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final page = _controller.hasClients
                        ? _controller.page ?? _currentPage.toDouble()
                        : _currentPage.toDouble();
                    final distance = (page - index).clamp(-1.0, 1.0).toDouble();
                    final depth = 1 - distance.abs() * 0.055;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0014)
                        ..rotateY(distance * -0.09)
                        ..scaleByDouble(depth, depth, depth, 1),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 4, 6, 12),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(24),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () => _showClubDetails(context, club),
                            child: Ink(
                              decoration: BoxDecoration(
                                color: appSurfaceColor,
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.18),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.12),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      appSurfaceColor,
                                      surface,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 46,
                                            height: 46,
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.9),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: accent.withValues(
                                                      alpha: 0.22),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              club.$2,
                                              style:
                                                  const TextStyle(fontSize: 24),
                                            ),
                                          ),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.75),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(Icons.touch_app_rounded,
                                                    size: 14, color: accent),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Дэлгэрэнгүй',
                                                  style: TextStyle(
                                                    color: accent,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        club.$3,
                                        style: TextStyle(
                                          color: appTextColor,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        club.$4,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: appMutedTextColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const Spacer(),
                                      SizedBox(
                                        height: 38,
                                        width: double.infinity,
                                        child: FilledButton.icon(
                                          key: ValueKey(
                                            'club-register-card-${club.$1}',
                                          ),
                                          style: FilledButton.styleFrom(
                                            backgroundColor:
                                                hasApplied ? kDeep : accent,
                                            foregroundColor: Colors.white,
                                            disabledBackgroundColor:
                                                kDeep.withValues(alpha: 0.6),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 14),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          onPressed: hasApplied
                                              ? null
                                              : () => _showClubRegistration(
                                                    context,
                                                    club,
                                                  ),
                                          icon: Icon(
                                            hasApplied
                                                ? Icons.check_rounded
                                                : Icons
                                                    .app_registration_rounded,
                                            size: 17,
                                          ),
                                          label: Text(
                                            hasApplied
                                                ? 'Хүсэлт илгээсэн'
                                                : 'Бүртгүүлэх',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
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
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var index = 0; index < widget.clubs.length; index++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: index == _currentPage ? 18 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: index == _currentPage
                        ? kPri
                        : kPri.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              const SizedBox(width: 8),
              Text(
                '${_currentPage + 1} / ${widget.clubs.length}',
                style: const TextStyle(
                  color: Colors.black45,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      );
}

void _flyFavoriteToProfile(
  BuildContext context,
  BuildContext sourceContext,
  GlobalKey destinationKey,
) {
  final overlay = Overlay.of(context);
  final sourceRenderObject = sourceContext.findRenderObject();
  final destinationRenderObject =
      destinationKey.currentContext?.findRenderObject();
  final overlayRenderObject = overlay.context.findRenderObject();
  if (sourceRenderObject is! RenderBox ||
      destinationRenderObject is! RenderBox ||
      overlayRenderObject is! RenderBox) {
    return;
  }

  final start = overlayRenderObject.globalToLocal(
    sourceRenderObject.localToGlobal(
      sourceRenderObject.size.center(Offset.zero),
    ),
  );
  final end = overlayRenderObject.globalToLocal(
    destinationRenderObject.localToGlobal(
      destinationRenderObject.size.center(Offset.zero),
    ),
  );
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _FlyingMail(
      start: start,
      end: end,
      onFinished: () {
        if (entry.mounted) entry.remove();
      },
    ),
  );
  overlay.insert(entry);
}

class _FlyingMail extends StatefulWidget {
  const _FlyingMail({
    required this.start,
    required this.end,
    required this.onFinished,
  });

  final Offset start;
  final Offset end;
  final VoidCallback onFinished;

  @override
  State<_FlyingMail> createState() => _FlyingMailState();
}

class _FlyingMailState extends State<_FlyingMail>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onFinished();
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final progress = Curves.easeInOutCubic.transform(_controller.value);
          final arc = math.sin(math.pi * progress);
          final position = Offset.lerp(widget.start, widget.end, progress)! +
              Offset(0, -56 * arc);
          final opacity =
              (1 - ((progress - 0.78) / 0.22).clamp(0, 1)).toDouble();
          return Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  Positioned(
                    left: position.dx - 18,
                    top: position.dy - 18,
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.rotate(
                        angle: 0.35 * progress,
                        child: Transform.scale(
                          scale: 1 - progress * 0.35,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFE0A0B2),
                                  Color(0xFFA34C68),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFA34C68)
                                      .withValues(alpha: 0.4),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.mark_email_unread_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
}

class _FavoriteHeartButton extends StatefulWidget {
  const _FavoriteHeartButton({
    super.key,
    required this.isSaved,
    required this.onToggle,
    required this.onSaved,
    required this.onAnimationComplete,
  });

  final bool isSaved;
  final Future<void> Function(bool) onToggle;
  final ValueChanged<BuildContext> onSaved;
  final VoidCallback onAnimationComplete;

  @override
  State<_FavoriteHeartButton> createState() => _FavoriteHeartButtonState();
}

class _FavoriteHeartButtonState extends State<_FavoriteHeartButton> {
  bool? _localIsSaved;
  bool _isPulsing = false;
  bool _isSaving = false;
  int _burstSequence = 0;
  Timer? _pulseTimer;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_isSaving) return;
    final saving = !(_localIsSaved ?? widget.isSaved);
    setState(() => _isSaving = true);
    try {
      await widget.onToggle(saving);
      if (!mounted) return;
      _pulseTimer?.cancel();
      setState(() {
        _localIsSaved = saving;
        _isPulsing = true;
        _burstSequence++;
      });
      if (saving) widget.onSaved(context);
      _pulseTimer = Timer(const Duration(milliseconds: 180), () {
        if (mounted) setState(() => _isPulsing = false);
      });
      Future<void>.delayed(const Duration(milliseconds: 520), () {
        if (mounted) widget.onAnimationComplete();
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _localIsSaved = widget.isSaved;
        _isPulsing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Зарыг хадгалж чадсангүй: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void didUpdateWidget(covariant _FavoriteHeartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_localIsSaved == widget.isSaved) _localIsSaved = null;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              child: TweenAnimationBuilder<double>(
                key: ValueKey(_burstSequence),
                tween: Tween(
                  begin: _burstSequence == 0 ? 1.0 : 0.0,
                  end: 1.0,
                ),
                duration: const Duration(milliseconds: 520),
                builder: (context, progress, _) => CustomPaint(
                  key: const ValueKey('job-favorite-burst'),
                  size: const Size(62, 62),
                  painter: _HeartBurstPainter(progress),
                ),
              ),
            ),
            AnimatedScale(
              key: const ValueKey('job-favorite-scale'),
              scale: _isPulsing ? 1.55 : 1,
              duration: Duration(milliseconds: _isPulsing ? 160 : 300),
              curve: Curves.easeOutBack,
              child: IconButton(
                tooltip: (_localIsSaved ?? widget.isSaved)
                    ? 'Хадгалснаас хасах'
                    : 'Хадгалсан заруудад нэмэх',
                onPressed: _isSaving ? null : _toggle,
                style: IconButton.styleFrom(
                  foregroundColor: (_localIsSaved ?? widget.isSaved)
                      ? appAccentColor
                      : kDeep,
                  backgroundColor: appSurfaceColor.withValues(alpha: 0.96),
                  minimumSize: const Size(44, 44),
                  maximumSize: const Size(44, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        (_localIsSaved ?? widget.isSaved)
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 20,
                      ),
              ),
            ),
          ],
        ),
      );
}

class _HeartBurstPainter extends CustomPainter {
  const _HeartBurstPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final distance = 4 + progress * 22;
    final radius = 3.2 * (1 - progress);
    final paint = Paint()..color = kPri.withValues(alpha: 1 - progress);
    for (var index = 0; index < 8; index++) {
      final angle = index * math.pi / 4;
      final point = center +
          Offset(math.cos(angle) * distance, math.sin(angle) * distance);
      canvas.drawCircle(point, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_HeartBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _HomeGleam extends StatelessWidget {
  const _HomeGleam({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 2400),
        curve: Curves.easeInOutCubic,
        builder: (context, progress, _) => Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  key: const ValueKey('home-background-hologram'),
                  painter: _DepthBackgroundPainter(
                    progress: progress,
                    isDark: app.isDarkMode,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _GleamPainter(progress)),
              ),
            ),
            child,
          ],
        ),
      );
}

class _HomeHeroDecoration extends StatefulWidget {
  const _HomeHeroDecoration({
    required this.child,
    required this.isDark,
  });

  final Widget child;
  final bool isDark;

  @override
  State<_HomeHeroDecoration> createState() => _HomeHeroDecorationState();
}

class _HomeHeroDecorationState extends State<_HomeHeroDecoration>
    with SingleTickerProviderStateMixin {
  static const _handleSize = Size(84, 56);
  final _studyObjectPosition = ValueNotifier<Offset>(const Offset(0.96, 0.88));
  late final AnimationController _floatController;
  int? _activePointer;
  Offset _grabOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    _studyObjectPosition.dispose();
    super.dispose();
  }

  void _startDragging(PointerDownEvent event) {
    final box = context.findRenderObject()! as RenderBox;
    final maxLeft = math.max(0.0, box.size.width - _handleSize.width);
    final maxTop = math.max(0.0, box.size.height - _handleSize.height);
    final topLeft = Offset(
      _studyObjectPosition.value.dx * maxLeft,
      _studyObjectPosition.value.dy * maxTop,
    );
    final localPosition = box.globalToLocal(event.position);
    if (localPosition.dx < topLeft.dx ||
        localPosition.dx > topLeft.dx + _handleSize.width ||
        localPosition.dy < topLeft.dy ||
        localPosition.dy > topLeft.dy + _handleSize.height) {
      return;
    }
    _activePointer = event.pointer;
    _grabOffset = localPosition - topLeft;
  }

  void _dragObject(PointerMoveEvent event) {
    if (_activePointer != event.pointer) return;
    final box = context.findRenderObject()! as RenderBox;
    final maxLeft = math.max(0.0, box.size.width - _handleSize.width);
    final maxTop = math.max(0.0, box.size.height - _handleSize.height);
    final localPosition = box.globalToLocal(event.position);
    final left = (localPosition.dx - _grabOffset.dx).clamp(0.0, maxLeft);
    final top = (localPosition.dy - _grabOffset.dy).clamp(0.0, maxTop);
    _studyObjectPosition.value = Offset(
      maxLeft == 0 ? 0 : left / maxLeft,
      maxTop == 0 ? 0 : top / maxTop,
    );
  }

  void _stopDragging(PointerEvent event) {
    if (_activePointer == event.pointer) _activePointer = null;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _floatController,
        builder: (context, _) => ValueListenableBuilder<Offset>(
          valueListenable: _studyObjectPosition,
          builder: (context, position, _) => Listener(
            key: const ValueKey('home-study-object-drag-listener'),
            behavior: HitTestBehavior.translucent,
            onPointerDown: _startDragging,
            onPointerMove: _dragObject,
            onPointerUp: _stopDragging,
            onPointerCancel: _stopDragging,
            child: KeyedSubtree(
              key: const ValueKey('home-study-object-layer'),
              child: CustomPaint(
                key: ValueKey(
                  'home-study-position-${position.dx.toStringAsFixed(3)}-'
                  '${position.dy.toStringAsFixed(3)}',
                ),
                painter: _HeroStudyObjectPainter(
                  isDark: widget.isDark,
                  progress: _floatController.value,
                  position: position,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      );
}

class _DepthBackgroundPainter extends CustomPainter {
  const _DepthBackgroundPainter({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final background = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFF1B1116), Color(0xFF24171E), Color(0xFF1B1116)]
          : const [Color(0xFFFFF8FA), Color(0xFFF9EDF1), Color(0xFFFFF8FA)],
    );
    canvas.drawRect(bounds, Paint()..shader = background.createShader(bounds));

    void sphere(Offset origin, double radius, double phase) {
      final drift = (1 - progress) * 18;
      final center = origin + Offset(-drift * phase, drift * (1 - phase));
      canvas.drawCircle(
        center.translate(0, radius * 0.18),
        radius * 0.92,
        Paint()
          ..color = (isDark ? const Color(0xFF090609) : const Color(0xFF8D1538))
              .withValues(alpha: isDark ? 0.12 : 0.055)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.22),
      );
      final colors = isDark
          ? const [
              Color(0x24E6A3B5),
              Color(0x1D8D435D),
              Color(0x001B1116),
            ]
          : const [
              Color(0x45FFFFFF),
              Color(0x1AA34C68),
              Color(0x008D1538),
            ];
      final shader = RadialGradient(
        center: const Alignment(-0.38, -0.46),
        radius: 0.92,
        colors: colors,
        stops: const [0, 0.48, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, Paint()..shader = shader);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = (isDark ? const Color(0xFF9A6578) : const Color(0xFFA34C68))
              .withValues(alpha: isDark ? 0.10 : 0.09)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    sphere(
        Offset(size.width * 0.98, size.height * 0.23), size.width * 0.22, 0.35);
    sphere(
        Offset(size.width * 0.02, size.height * 0.56), size.width * 0.16, 0.8);
    sphere(
        Offset(size.width * 0.95, size.height * 0.91), size.width * 0.27, 0.6);
  }

  @override
  bool shouldRepaint(_DepthBackgroundPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}

class _HeroStudyObjectPainter extends CustomPainter {
  const _HeroStudyObjectPainter({
    required this.isDark,
    required this.progress,
    required this.position,
  });

  final bool isDark;
  final double progress;
  final Offset position;

  @override
  void paint(Canvas canvas, Size size) {
    const handleSize = Size(84, 56);
    final center = Offset(
      position.dx * math.max(0, size.width - handleSize.width) +
          handleSize.width / 2,
      position.dy * math.max(0, size.height - handleSize.height) +
          handleSize.height / 2,
    );
    final float = Offset(
      math.sin(progress * math.pi * 2) * 3,
      math.cos(progress * math.pi * 2) * 4,
    );

    canvas.save();
    canvas.translate(center.dx + float.dx, center.dy + float.dy);
    canvas.rotate(math.sin(progress * math.pi * 2) * 0.035);

    final shadowColor = Colors.black.withValues(alpha: isDark ? 0.22 : 0.15);
    canvas.drawOval(
      const Rect.fromLTRB(-36, 12, 38, 27),
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final leftPage = Path()
      ..moveTo(0, -13)
      ..quadraticBezierTo(-20, -20, -36, -12)
      ..lineTo(-34, 13)
      ..quadraticBezierTo(-16, 8, 0, 20)
      ..close();
    final rightPage = Path()
      ..moveTo(0, -13)
      ..quadraticBezierTo(20, -20, 36, -12)
      ..lineTo(34, 13)
      ..quadraticBezierTo(16, 8, 0, 20)
      ..close();
    final pageFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0x66F2D8E0), Color(0x337F4055)]
            : const [Color(0x66FFFFFF), Color(0x44E7A8BA)],
      ).createShader(const Rect.fromLTRB(-38, -22, 38, 22));
    canvas.drawPath(leftPage, pageFill);
    canvas.drawPath(rightPage, pageFill);
    canvas.drawPath(
      leftPage,
      Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.30 : 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawPath(
      rightPage,
      Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.30 : 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final ink = Paint()
      ..color = Colors.white.withValues(alpha: isDark ? 0.19 : 0.26)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 3; index++) {
      final y = -7.0 + index * 6;
      canvas.drawLine(Offset(-27, y), Offset(-8, y + 3), ink);
      canvas.drawLine(Offset(8, y + 3), Offset(27, y), ink);
    }
    canvas.drawLine(
      const Offset(0, -13),
      const Offset(0, 20),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.42)
        ..strokeWidth = 1.5,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeroStudyObjectPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.progress != progress ||
      oldDelegate.position != position;
}

class _GleamPainter extends CustomPainter {
  const _GleamPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final shader = LinearGradient(
      begin: Alignment(-2 + progress * 4, -1),
      end: Alignment(-1 + progress * 4, 1),
      colors: [
        Colors.transparent,
        Colors.white.withValues(alpha: 0.025),
        Colors.white.withValues(alpha: 0.10),
        Colors.white.withValues(alpha: 0.025),
        Colors.transparent,
      ],
      stops: const [0, 0.35, 0.5, 0.65, 1],
    ).createShader(bounds);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = shader
        ..blendMode = BlendMode.screen,
    );
  }

  @override
  bool shouldRepaint(_GleamPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ===== НҮҮР =====
class _HomeTopMenus extends StatelessWidget {
  const _HomeTopMenus({required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  Widget _menu({
    required BuildContext context,
    required String label,
    required IconData icon,
    required List<(IconData, String, VoidCallback)> options,
  }) {
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(appSurfaceColor),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(14),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      menuChildren: [
        for (var i = 0; i < options.length; i++)
          TweenAnimationBuilder<double>(
            key: ValueKey('$label-option-$i'),
            duration: Duration(milliseconds: 180 + (i * 55)),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.7, end: 1),
            builder: (context, value, child) => Transform.translate(
              offset: Offset((1 - value) * 18, 0),
              child: Opacity(opacity: value, child: child),
            ),
            child: MenuItemButton(
              leadingIcon: Icon(options[i].$1, size: 18, color: appAccentColor),
              onPressed: options[i].$3,
              child: Text(
                options[i].$2,
                style: TextStyle(
                  color: appTextColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
      builder: (context, controller, _) => OutlinedButton(
        key: ValueKey('home-top-menu-$label'),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.white.withValues(alpha: 0.14),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
          padding: const EdgeInsets.symmetric(horizontal: 9),
          minimumSize: const Size(0, 38),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 3),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        key: const ValueKey('home-top-menus'),
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _menu(
              context: context,
              label: 'Нүүр',
              icon: Icons.home_rounded,
              options: [
                (Icons.home_outlined, 'Нүүр хуудас', () => onOpenTab(0)),
                (
                  Icons.person_search_rounded,
                  'Оюутан хайх',
                  () => _showStudentSearch(context),
                ),
                (Icons.person_outline_rounded, 'Профайл', () => onOpenTab(4)),
              ],
            ),
            const SizedBox(width: 8),
            _menu(
              context: context,
              label: 'Зар',
              icon: Icons.storefront_rounded,
              options: [
                (Icons.storefront_outlined, 'Зарын дэлгэц', () => onOpenTab(1)),
                (
                  Icons.add_circle_outline_rounded,
                  'Зар нэмэх',
                  () => addItemSheet(context),
                ),
              ],
            ),
            const SizedBox(width: 8),
            _menu(
              context: context,
              label: 'Самбар',
              icon: Icons.forum_rounded,
              options: [
                (Icons.forum_outlined, 'Оюутнуудын самбар', () => onOpenTab(2)),
                (
                  Icons.edit_note_rounded,
                  'Нийтлэл нэмэх',
                  () => addPostSheet(context),
                ),
              ],
            ),
          ],
        ),
      );
}

// ===== НҮҮР =====

class _HomeAnnouncementCard extends StatelessWidget {
  const _HomeAnnouncementCard({
    super.key,
    required this.index,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final int index;
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('home-announcement-card-$index'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: appSurfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: appSoftColor),
              boxShadow: [
                BoxShadow(
                  color: kPri.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: appSoftColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(icon, style: const TextStyle(fontSize: 23)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: appTextColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: appMutedTextColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 15, color: appAccentColor),
              ],
            ),
          ),
        ),
      );
}

class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.onOpenTab,
    required this.profileDestinationKey,
    required this.onOpenNotifications,
  });

  final ValueChanged<int> onOpenTab;
  final GlobalKey profileDestinationKey;
  final VoidCallback onOpenNotifications;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int _activeAnnouncement = 0;
  Timer? _announcementTimer;

  ValueChanged<int> get onOpenTab => widget.onOpenTab;
  GlobalKey get profileDestinationKey => widget.profileDestinationKey;
  VoidCallback get onOpenNotifications => widget.onOpenNotifications;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(app.loadSuggestions());
      if (mounted) unawaited(app.loadSavedJobs());
    });
    _announcementTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      setState(() {
        _activeAnnouncement =
            (_activeAnnouncement + 1) % _homeAnnouncements.length;
      });
    });
  }

  @override
  void dispose() {
    _announcementTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          final u = app.me!;
          final tip = campusTips[app.campusTipIdx % campusTips.length];
          final n = DateTime.now();
          const events = <(String, String, String, String)>[
            (
              '🌐',
              'Статик вебийн тэмцээн',
              'HTML, CSS ашиглан статик веб хуудас бүтээх тэмцээн.',
              'Огноо: удахгүй',
            ),
            (
              '🧩',
              'Математик логик',
              'Математик сэтгэлгээ, логикийн бодлогоор өрсөлдөнө.',
              'Огноо: удахгүй',
            ),
            (
              '📋',
              'Зохион байгуулах тэмцээн',
              'Зохион байгуулах ур чадвараа сорих тэмцээн.',
              'Огноо: удахгүй',
            ),
            (
              '💻',
              'Компьютер хэрэглээний тэмцээн',
              'Компьютер болон оффисын программуудын хэрэглээгээ сорь.',
              'Огноо: удахгүй',
            ),
          ];
          const clubs = <(String, String, String, String)>[
            ('sandbox', '🧪', 'Sandbox Club', 'Туршилт, шинэ санаа'),
            ('movie', '🎬', 'Movie Club', 'Кино үзвэр, хэлэлцүүлэг'),
            ('algorithm', '🧠', 'Algorithm Club', 'Алгоритм, бодлого, код'),
            (
              'table-tennis',
              '🏓',
              'Table Tennis Club',
              'Теннис, бэлтгэл тэмцээн'
            ),
          ];
          final visibleJobs = jobs
              .where((job) =>
                  app.homeJobFilter == 'Бүгд' ||
                  job.category == app.homeJobFilter)
              .toList();

          return _HomeGleam(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SnowfallBanner(
                  decoration: gradient,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    MediaQuery.of(c).padding.top + 18,
                    20,
                    52,
                  ),
                  child: _HomeHeroDecoration(
                    isDark: app.isDarkMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: kPri,
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/mandakh_logo_white.png',
                                  key:
                                      const ValueKey('mandakh-white-logo-home'),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Campus Hub',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Мандах МТ Их Сургууль',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              key: const ValueKey('student-search'),
                              tooltip: 'Оюутан хайх',
                              onPressed: () => _showStudentSearch(c),
                              style: IconButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.14),
                                minimumSize: const Size(46, 46),
                                padding: EdgeInsets.zero,
                              ),
                              icon: const Icon(Icons.person_search_rounded),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Мэдэгдэл',
                              onPressed: widget.onOpenNotifications,
                              style: IconButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.14),
                                minimumSize: const Size(46, 46),
                                padding: EdgeInsets.zero,
                              ),
                              icon: Badge(
                                isLabelVisible: app.unreadNotificationCount > 0,
                                label: Text('${app.unreadNotificationCount}'),
                                child: const Icon(Icons.notifications_none),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Semantics(
                              button: true,
                              label: 'Профайл нээх',
                              child: GestureDetector(
                                key: const ValueKey('home-profile-avatar'),
                                onTap: () => widget.onOpenTab(4),
                                child: _AnimatedHomeAvatar(
                                  initial: u.name.isEmpty
                                      ? '?'
                                      : u.name[0].toUpperCase(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Сайн уу, ${u.name}! ☀️',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Өнөөдрийн хэрэгтэй мэдээлэл энд байна.',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _homeHeaderTag(Icons.school_outlined, u.faculty),
                            _homeHeaderTag(
                              Icons.calendar_today_outlined,
                              '${u.year}-р курс · ${n.month}/${n.day}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _HomeTopMenus(onOpenTab: onOpenTab),
                      ],
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: Container(
                    key: const ValueKey('campus-tip-card'),
                    margin: const EdgeInsets.symmetric(horizontal: 18),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: app.isDarkMode
                            ? const [
                                Color(0xFF321B25),
                                Color(0xFF783249),
                              ]
                            : const [kInk, kPri],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: kPri.withValues(alpha: 0.22),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: GestureDetector(
                      onHorizontalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        if (velocity.abs() < 100) return;
                        final step = velocity < 0 ? 1 : -1;
                        app.campusTipIdx =
                            (app.campusTipIdx + step + campusTips.length) %
                                campusTips.length;
                        app.change();
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              tip.$1,
                              style: const TextStyle(fontSize: 27),
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'ӨДРИЙН ЗӨВЛӨМЖ',
                                        style: TextStyle(
                                          color: Color(0xFFE0A0B2),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.9,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${app.campusTipIdx + 1} / ${campusTips.length}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 260),
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.12),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  ),
                                  child: Column(
                                    key: ValueKey(app.campusTipIdx),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tip.$2,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        tip.$3,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 9),
                                Row(
                                  children: [
                                    for (var index = 0;
                                        index < campusTips.length;
                                        index++)
                                      InkWell(
                                        key: ValueKey('campus-tip-dot-$index'),
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: () {
                                          app.campusTipIdx = index;
                                          app.change();
                                        },
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(right: 6),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 220),
                                            width: index == app.campusTipIdx
                                                ? 18
                                                : 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: index == app.campusTipIdx
                                                  ? const Color(0xFFE0A0B2)
                                                  : Colors.white38,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                          ),
                                        ),
                                      ),
                                    const Spacer(),
                                    const Icon(
                                      Icons.swipe_rounded,
                                      color: Colors.white54,
                                      size: 15,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: title('Ажил, дадлагын зар 💼')),
                                Text(
                                  'ЖИШЭЭ',
                                  style: TextStyle(
                                    color: appAccentColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 38,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _homeJobFilters.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final filter = _homeJobFilters[index];
                                  final selected = app.homeJobFilter == filter;
                                  return ChoiceChip(
                                    key: ValueKey('home-job-filter-$filter'),
                                    label: Text(filter),
                                    selected: selected,
                                    showCheckmark: false,
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: appSurfaceColor,
                                    selectedColor: app.isDarkMode
                                        ? const Color(0xFF8D435D)
                                        : kPri,
                                    side: BorderSide(
                                      color: selected ? kPri : appSoftColor,
                                    ),
                                    labelStyle: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : appTextColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    onSelected: (_) {
                                      app.homeJobFilter = filter;
                                      app.change();
                                    },
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 10),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                mainAxisExtent: 248,
                              ),
                              itemCount: visibleJobs.length,
                              itemBuilder: (context, i) {
                                final job = visibleJobs[i];
                                final jobIndex = jobs.indexOf(job);
                                final isSaved = app.saved.contains(job.id);
                                final categoryColor = app.isDarkMode
                                    ? const Color(0xFFE0A0B2)
                                    : kPri;
                                return Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(22),
                                  child: InkWell(
                                    key: ValueKey('home-job-card-$jobIndex'),
                                    borderRadius: BorderRadius.circular(22),
                                    onTap: () => _showJobDetails(c, job),
                                    child: Ink(
                                      decoration: cardBox(),
                                      child: Stack(
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                height: 110,
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: appSoftColor,
                                                  borderRadius:
                                                      BorderRadius.vertical(
                                                    top: Radius.circular(16),
                                                  ),
                                                ),
                                                child: Center(
                                                  child: job.emoji
                                                          .startsWith('http')
                                                      ? ClipRRect(
                                                          borderRadius:
                                                              const BorderRadius
                                                                  .vertical(
                                                            top:
                                                                Radius.circular(
                                                                    16),
                                                          ),
                                                          child: Image.network(
                                                            job.emoji,
                                                            height: 110,
                                                            width:
                                                                double.infinity,
                                                            fit: BoxFit.cover,
                                                            errorBuilder:
                                                                (_, __, ___) =>
                                                                    Text(
                                                              '💼',
                                                              style: TextStyle(
                                                                  fontSize: 48),
                                                            ),
                                                          ),
                                                        )
                                                      : Text(
                                                          job.emoji,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 48),
                                                        ),
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(10.0),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      job.title,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 13,
                                                        color: appTextColor,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      job.company,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color:
                                                            appMutedTextColor,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      job.pay,
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontSize: 12,
                                                        color: categoryColor,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 7),
                                                    SizedBox(
                                                      height: 30,
                                                      width: double.infinity,
                                                      child:
                                                          OutlinedButton.icon(
                                                        style: OutlinedButton
                                                            .styleFrom(
                                                          foregroundColor:
                                                              categoryColor,
                                                          padding:
                                                              EdgeInsets.zero,
                                                          visualDensity:
                                                              VisualDensity
                                                                  .compact,
                                                          side: BorderSide(
                                                            color: categoryColor
                                                                .withValues(
                                                                    alpha: 0.3),
                                                          ),
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                          ),
                                                        ),
                                                        onPressed: () =>
                                                            _showJobDetails(
                                                                c, job),
                                                        icon: const Icon(
                                                          Icons
                                                              .arrow_outward_rounded,
                                                          size: 14,
                                                        ),
                                                        label: const Text(
                                                          'Дэлгэрэнгүй',
                                                          style: TextStyle(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: appRaisedSurfaceColor
                                                    .withValues(alpha: 0.94),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                job.category,
                                                style: TextStyle(
                                                  color: categoryColor,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: _FavoriteHeartButton(
                                              key: ValueKey(
                                                  'job-favorite-$jobIndex'),
                                              isSaved: isSaved,
                                              onToggle: (saving) async {
                                                await app.setJobSaved(
                                                  job.id,
                                                  saving,
                                                );
                                                if (c.mounted) {
                                                  ScaffoldMessenger.of(c)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        saving
                                                            ? 'Профайлын хадгалсан заруудад нэмлээ'
                                                            : 'Хадгалсан зараас хаслаа',
                                                      ),
                                                      duration: const Duration(
                                                        milliseconds: 1300,
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                              onAnimationComplete: app.change,
                                              onSaved: (buttonContext) =>
                                                  _flyFavoriteToProfile(
                                                c,
                                                buttonContext,
                                                widget.profileDestinationKey,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: Row(
                          children: [
                            Expanded(
                              child: title('Сургалтын албаны мэдээ'),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: appAccentColor.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: appAccentColor.withValues(alpha: 0.16),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 12,
                                    color: appAccentColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'ЖИШЭЭ',
                                    style: TextStyle(
                                      color: appAccentColor,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: SizedBox(
                          height: 112,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 900),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (transitionChild, animation) {
                              final childKey = transitionChild.key;
                              final pageIndex = childKey is ValueKey<int>
                                  ? childKey.value
                                  : -1;
                              final isLeaving =
                                  animation.status == AnimationStatus.reverse;
                              return AnimatedBuilder(
                                animation: animation,
                                child: transitionChild,
                                builder: (context, animatedChild) {
                                  final progress =
                                      Curves.easeInOutCubic.transform(
                                    animation.value,
                                  );
                                  final remaining = 1 - progress;
                                  final rotation =
                                      (isLeaving ? 1 : -1) * 0.78 * remaining;
                                  final slide =
                                      (isLeaving ? -1 : 1) * 46 * remaining;
                                  return Opacity(
                                    opacity: progress,
                                    child: Transform.translate(
                                      offset: Offset(slide, 2 * remaining),
                                      child: Transform(
                                        key: ValueKey(
                                          'home-announcement-page-turn-$pageIndex',
                                        ),
                                        alignment: Alignment.centerLeft,
                                        transform: Matrix4.identity()
                                          ..setEntry(3, 2, 0.0016)
                                          ..rotateY(rotation),
                                        child: animatedChild,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            child: _HomeAnnouncementCard(
                              key: ValueKey<int>(_activeAnnouncement),
                              index: _activeAnnouncement,
                              icon: _homeAnnouncements[_activeAnnouncement].$1,
                              title: _homeAnnouncements[_activeAnnouncement].$2,
                              subtitle:
                                  _homeAnnouncements[_activeAnnouncement].$3,
                              onTap: () => _showHomeInfo(
                                c,
                                _homeAnnouncements[_activeAnnouncement].$2,
                                '${_homeAnnouncements[_activeAnnouncement].$3}\n\n'
                                'Сургалтын албаны жишээ мэдээлэл.',
                              ),
                            ),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 4,
                            right: 4,
                            top: 2,
                            bottom: 8,
                          ),
                          child: Row(
                            children: [
                              for (var index = 0;
                                  index < _homeAnnouncements.length;
                                  index++)
                                Padding(
                                  key: ValueKey(
                                    'home-announcement-dot-$index',
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 6,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 280),
                                    width:
                                        index == _activeAnnouncement ? 22 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: index == _activeAnnouncement
                                          ? appAccentColor
                                          : appMutedTextColor.withValues(
                                              alpha: 0.28),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              Text(
                                '${(_activeAnnouncement + 1).toString().padLeft(2, '0')} / '
                                '${_homeAnnouncements.length.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: appMutedTextColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: Row(
                          children: [
                            Expanded(child: title('Эвент, тэмцээн')),
                            Text(
                              'ЖИШЭЭ',
                              style: TextStyle(
                                color: appAccentColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: SizedBox(
                          height: 232,
                          child: ListView.separated(
                            key: const ValueKey('home-competition-carousel'),
                            scrollDirection: Axis.horizontal,
                            itemCount: events.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final event = events[index];
                              final colors = app.isDarkMode
                                  ? const [
                                      Color(0xFF422331),
                                      Color(0xFF824058),
                                    ]
                                  : const [kInk, kPri];
                              return SizedBox(
                                width: 280,
                                child: Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(22),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(22),
                                    onTap: () =>
                                        _showCompetitionDetails(c, event),
                                    child: Ink(
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: colors,
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                event.$1,
                                                style: const TextStyle(
                                                    fontSize: 34),
                                              ),
                                              const Spacer(),
                                              const Icon(
                                                Icons.arrow_outward_rounded,
                                                color: Colors.white70,
                                              ),
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                event.$2,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                event.$3,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    color: Colors.white70),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            event.$4,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: Row(
                          children: [
                            Expanded(child: title('Клубт бүртгүүлэх')),
                            Text(
                              'ЖИШЭЭ',
                              style: TextStyle(
                                color: appAccentColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: _ClubCarousel(clubs: clubs),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: title('Санал, гомдлын хайрцаг 💌'),
                            ),
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                foregroundColor: kPri,
                                backgroundColor: kSoft,
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: app.suggestionsSubmitting
                                  ? null
                                  : () async {
                                      final suggestion = await textDialog(
                                        c,
                                        'Санал, гомдол (нэрээ нууцлана)',
                                        'Саналаа бичнэ үү',
                                      );
                                      if (suggestion != null &&
                                          suggestion.trim().isNotEmpty) {
                                        try {
                                          await app
                                              .submitSuggestion(suggestion);
                                          if (c.mounted) {
                                            ScaffoldMessenger.of(c)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Санал амжилттай хадгалагдлаа.',
                                                ),
                                              ),
                                            );
                                          }
                                        } on Exception catch (error) {
                                          if (c.mounted) {
                                            ScaffoldMessenger.of(c)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Саналыг хадгалж чадсангүй: $error',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.add, size: 18),
                              label: Text(
                                app.suggestionsSubmitting
                                    ? 'Хадгалж байна...'
                                    : 'Санал бичих',
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 140,
                        child: app.suggestionsLoading && app.sug.isEmpty
                            ? const Center(
                                child: CircularProgressIndicator.adaptive(),
                              )
                            : app.suggestionsError != null && app.sug.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          app.suggestionsError ??
                                              'Санал татаж чадсангүй.',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: appMutedTextColor,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () => unawaited(
                                            app.loadSuggestions(force: true),
                                          ),
                                          child: const Text('Дахин оролдох'),
                                        ),
                                      ],
                                    ),
                                  )
                                : app.sug.isEmpty
                                    ? Center(
                                        child: Text(
                                          'Одоогоор санал алга. Эхний саналаа бичээрэй.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: appMutedTextColor,
                                          ),
                                        ),
                                      )
                                    : ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: app.sug.length,
                                        separatorBuilder: (_, __) =>
                                            const SizedBox(width: 12),
                                        itemBuilder: (context, index) {
                                          final suggestion = app.sug[index];
                                          final voteCount = suggestion.votes +
                                              (suggestion.liked ? 1 : 0);
                                          final cardWidth =
                                              (MediaQuery.sizeOf(c).width - 48)
                                                  .clamp(280.0, 360.0)
                                                  .toDouble();
                                          return Container(
                                            width: cardWidth,
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  appSurfaceColor,
                                                  appRaisedSurfaceColor,
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(color: kSoft),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: kPri.withValues(
                                                      alpha: 0.07),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .lightbulb_outline_rounded,
                                                      color: kPri,
                                                      size: 18,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: Text(
                                                        'Оюутны санал',
                                                        style: TextStyle(
                                                          color: kPri,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      '${index + 1}/${app.sug.length}',
                                                      style: TextStyle(
                                                        color:
                                                            appMutedTextColor,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Expanded(
                                                  child: Text(
                                                    suggestion.text,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      color: appTextColor,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: ActionChip(
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    avatar: AnimatedSwitcher(
                                                      duration: const Duration(
                                                        milliseconds: 220,
                                                      ),
                                                      transitionBuilder:
                                                          (child, animation) =>
                                                              ScaleTransition(
                                                        scale: animation,
                                                        child: child,
                                                      ),
                                                      child: Icon(
                                                        suggestion.liked
                                                            ? Icons.thumb_up
                                                            : Icons
                                                                .thumb_up_outlined,
                                                        key: ValueKey(
                                                            suggestion.liked),
                                                        size: 16,
                                                        color: suggestion.liked
                                                            ? Colors.white
                                                            : kPri,
                                                      ),
                                                    ),
                                                    label: AnimatedSwitcher(
                                                      duration: const Duration(
                                                        milliseconds: 220,
                                                      ),
                                                      child: Text(
                                                        '$voteCount',
                                                        key:
                                                            ValueKey(voteCount),
                                                        style: TextStyle(
                                                          color:
                                                              suggestion.liked
                                                                  ? Colors.white
                                                                  : kPri,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                      ),
                                                    ),
                                                    backgroundColor:
                                                        suggestion.liked
                                                            ? kPri
                                                            : kSoft,
                                                    onPressed: () {
                                                      suggestion.liked =
                                                          !suggestion.liked;
                                                      app.change();
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}

// ===== САМБАР =====
Future<void> _editBoardPost(BuildContext context, Post post) async {
  final controller = TextEditingController(text: post.text);
  final text = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Пост засах'),
      content: TextField(
        controller: controller,
        minLines: 3,
        maxLines: 8,
        maxLength: 2000,
        decoration: const InputDecoration(labelText: 'Постын текст'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Болих'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: const Text('Хадгалах'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (text == null || text.isEmpty) return;
  try {
    await app.updatePost(post, text);
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Засаж чадсангүй: $error')));
    }
  }
}

Future<void> _deleteBoardPost(BuildContext context, Post post) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Пост устгах уу?'),
      content: const Text('Устгасан постыг буцаах боломжгүй.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Болих'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Устгах'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await app.deletePost(post);
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Устгаж чадсангүй: $error')));
    }
  }
}

class BoardTab extends StatefulWidget {
  final int? focusPostId;
  const BoardTab({super.key, this.focusPostId});

  @override
  State<BoardTab> createState() => _BoardTabState();
}

class _BoardTabState extends State<BoardTab> {
  String query = '';
  String category = 'Бүгд';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(app.loadPosts(force: widget.focusPostId != null));
    });
  }

  List<Post> get _displayPosts {
    final visible = app.posts.where((post) {
      final matchesQuery = query.isEmpty ||
          post.text.toLowerCase().contains(query.toLowerCase()) ||
          post.author.name.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = category == 'Бүгд' || post.category == category;
      return matchesQuery && matchesCategory;
    }).toList();
    final focusedId = widget.focusPostId;
    if (focusedId != null) {
      final index = visible.indexWhere((post) => post.backendId == focusedId);
      if (index > 0) visible.insert(0, visible.removeAt(index));
    }
    return visible;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) => SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              SnowfallBanner(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kInk, kPri],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(26)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Оюутнуудын самбар',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          width: 42,
                          height: 42,
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                              color: kPri, shape: BoxShape.circle),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/mandakh_logo_white.png',
                              key: const ValueKey('mandakh-white-logo-board'),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Асуулт асуух, мэдлэгээ хуваалцаарай',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    SearchBar(
                      hintText: 'Хэлэлцүүлэг хайх...',
                      hintStyle: const WidgetStatePropertyAll(
                        TextStyle(color: Colors.white70),
                      ),
                      textStyle: const WidgetStatePropertyAll(
                        TextStyle(color: Colors.white),
                      ),
                      elevation: const WidgetStatePropertyAll(0),
                      backgroundColor:
                          const WidgetStatePropertyAll(Color(0x33FFFFFF)),
                      leading: const Icon(Icons.search, color: Colors.white),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onChanged: (value) => setState(() => query = value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final item in [
                      'Бүгд',
                      'Шалгалт',
                      'Материал',
                      'Асуулт',
                      'Чөлөө',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(item),
                          selected: category == item,
                          selectedColor: appAccentColor,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color:
                                category == item ? Colors.white : appTextColor,
                            fontWeight: FontWeight.w700,
                          ),
                          side: BorderSide(
                              color: category == item ? kPri : appSoftColor),
                          onSelected: (_) => setState(() => category = item),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (app.postsLoading && app.posts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (app.postsError != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: const Text('Нийтлэлүүдийг ачаалж чадсангүй'),
                    subtitle: Text(app.postsError!),
                    trailing: IconButton(
                      tooltip: 'Дахин ачаалах',
                      onPressed: () => unawaited(app.loadPosts(force: true)),
                      icon: const Icon(Icons.refresh),
                    ),
                  ),
                ),
              if (!app.postsLoading &&
                  app.postsError == null &&
                  app.posts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Одоогоор нийтлэл алга байна.')),
                ),
              for (final p in _displayPosts)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: cardBox().copyWith(
                    border: widget.focusPostId != null &&
                            p.backendId == widget.focusPostId
                        ? Border.all(color: kPri, width: 2)
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              key: ValueKey(
                                  'board-author-${p.backendId ?? p.hashCode}'),
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => Navigator.push(
                                c,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      StudentProfilePage(user: p.author),
                                ),
                              ),
                              child: Row(
                                children: [
                                  avatar(p.author, r: 16),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.author.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          '${p.author.year}-р курс · 2ц өмнө',
                                          style: TextStyle(
                                            color: appMutedTextColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: appSoftColor,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '#${p.category}',
                              style: const TextStyle(
                                  color: kPri,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11),
                            ),
                          ),
                          if (app.me != null &&
                              (p.author.code == app.me!.code ||
                                  app.me!.role == 'admin'))
                            PopupMenuButton<String>(
                              tooltip: 'Постын үйлдэл',
                              onSelected: (action) {
                                if (action == 'edit') {
                                  _editBoardPost(c, p);
                                } else if (action == 'delete') {
                                  _deleteBoardPost(c, p);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Засах'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Устгах'),
                                ),
                              ],
                            ),
                        ],
                      ),
                      if (p.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Text(
                            p.text,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      if (p.img != null || (p.imageUrl?.isNotEmpty ?? false))
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 420),
                              child: SizedBox(
                                width: double.infinity,
                                child: p.img != null
                                    ? Image.memory(
                                        p.img!,
                                        key: ValueKey(
                                          'board-post-image-'
                                          '${p.backendId ?? p.hashCode}',
                                        ),
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => Container(
                                          height: 180,
                                          color: appSoftColor,
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            color: appMutedTextColor,
                                            size: 32,
                                          ),
                                        ),
                                      )
                                    : Image.network(
                                        p.imageUrl!,
                                        key: ValueKey(
                                          'board-post-image-'
                                          '${p.backendId ?? p.hashCode}',
                                        ),
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => Container(
                                          height: 180,
                                          color: appSoftColor,
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            color: appMutedTextColor,
                                            size: 32,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      if (p.comments.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: appRaisedSurfaceColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '💬 ${p.comments.first.$1.name}: ${p.comments.first.$2}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                if (p.comments.length > 1) ...[
                                  const SizedBox(height: 6),
                                  if (p.showAllComments)
                                    for (final cm in p.comments.skip(1))
                                      Padding(
                                        padding: const EdgeInsets.only(top: 5),
                                        child: Text(
                                          '💬 ${cm.$1.name}: ${cm.$2}',
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                  TextButton(
                                    onPressed: () {
                                      p.showAllComments = !p.showAllComments;
                                      app.change();
                                    },
                                    style: TextButton.styleFrom(
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      padding: EdgeInsets.zero,
                                      foregroundColor: kPri,
                                    ),
                                    child: Text(
                                      p.showAllComments
                                          ? 'Сэтгэгдэл нуух'
                                          : 'Бусад ${p.comments.length - 1} сэтгэгдэл',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          TextButton.icon(
                            key: ValueKey(
                              'board-post-like-${p.backendId ?? p.hashCode}',
                            ),
                            onPressed: () async {
                              try {
                                await app.togglePostLike(p);
                              } on Exception catch (error) {
                                if (c.mounted) {
                                  ScaffoldMessenger.of(c).showSnackBar(
                                    SnackBar(content: Text('$error')),
                                  );
                                }
                              }
                            },
                            icon: Icon(
                              p.likedByMe
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 18,
                              color: appAccentColor,
                            ),
                            label: Text('${p.likeCount}'),
                          ),
                          TextButton.icon(
                            key: ValueKey(
                              'board-post-comment-${p.backendId ?? p.hashCode}',
                            ),
                            onPressed: () async {
                              final t = await textDialog(
                                c,
                                'Сэтгэгдэл',
                                'Сэтгэгдэл бичих...',
                              );
                              final comment = t?.trim();
                              if (comment != null && comment.isNotEmpty) {
                                try {
                                  await app.addPostComment(p, comment);
                                } on Exception catch (error) {
                                  if (c.mounted) {
                                    ScaffoldMessenger.of(c).showSnackBar(
                                      SnackBar(content: Text('$error')),
                                    );
                                  }
                                }
                              }
                            },
                            icon: const Icon(
                              Icons.mode_comment_outlined,
                              size: 18,
                            ),
                            label: Text('${p.comments.length}'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
}

class _PostTextControllerHost extends StatefulWidget {
  const _PostTextControllerHost({required this.builder});

  final Widget Function(BuildContext, TextEditingController) builder;

  @override
  State<_PostTextControllerHost> createState() =>
      _PostTextControllerHostState();
}

class _PostTextControllerHostState extends State<_PostTextControllerHost> {
  final _text = TextEditingController();

  @override
  Widget build(BuildContext context) => widget.builder(context, _text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }
}

void addPostSheet(BuildContext context) {
  Uint8List? img;
  var category = 'Материал';
  var isSubmitting = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: kInk.withAlpha(120),
    useSafeArea: true,
    constraints: BoxConstraints(
      maxWidth: 560,
      maxHeight: MediaQuery.of(context).size.height * .92,
    ),
    builder: (ctx) => _PostTextControllerHost(
      builder: (_, text) => StatefulBuilder(
        builder: (ctx, setM) => Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * .92,
          ),
          decoration: BoxDecoration(
            color: appSurfaceColor,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: kInk.withAlpha(35),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 20, 14, 18),
                decoration: gradient,
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(35),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.edit_note_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Шинэ нийтлэл',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Санаа, мэдээллээ оюутнуудтай хуваалцаарай',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      tooltip: 'Хаах',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withAlpha(25),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    22,
                    18,
                    22,
                    MediaQuery.of(ctx).viewInsets.bottom + 22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          avatar(app.me, r: 17),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              app.me?.name ?? 'Оюутан',
                              style: TextStyle(
                                color: appTextColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Icon(Icons.public_rounded,
                              color: kPri, size: 17),
                          const SizedBox(width: 5),
                          const Text(
                            'Оюутнуудад',
                            style: TextStyle(
                              color: kPri,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Ангилал сонгох',
                              style: TextStyle(
                                color: appTextColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            category,
                            style: const TextStyle(
                              color: kPri,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final item in [
                            'Шалгалт',
                            'Материал',
                            'Асуулт',
                            'Чөлөө',
                            'Бусад',
                          ])
                            ChoiceChip(
                              label: Text(item),
                              selected: category == item,
                              showCheckmark: false,
                              selectedColor: kPri,
                              backgroundColor: appRaisedSurfaceColor,
                              side: BorderSide(
                                color: category == item
                                    ? kPri
                                    : kPri.withAlpha(35),
                              ),
                              labelStyle: TextStyle(
                                color: category == item
                                    ? Colors.white
                                    : appTextColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                              onSelected: (_) => setM(() => category = item),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: text,
                        minLines: 4,
                        maxLines: 6,
                        onChanged: (_) => setM(() {}),
                        decoration: InputDecoration(
                          hintText: 'Юу хуваалцах гэж байгаагаа бичээрэй...',
                          hintStyle: TextStyle(
                            color: appMutedTextColor,
                            fontSize: 13,
                          ),
                          filled: true,
                          fillColor: appRaisedSurfaceColor,
                          contentPadding: const EdgeInsets.all(16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: BorderSide(color: kPri.withAlpha(32)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: BorderSide(color: kPri.withAlpha(32)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide:
                                const BorderSide(color: kPri, width: 1.4),
                          ),
                          counterText: '${text.text.length} тэмдэгт',
                          counterStyle: TextStyle(
                            color: appMutedTextColor,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () async {
                          final b = await pickImage();
                          if (b != null) setM(() => img = b);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          height: img == null ? 72 : 150,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: appRaisedSurfaceColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: kPri.withAlpha(38)),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: img == null
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate_outlined,
                                        size: 23, color: kPri),
                                    SizedBox(width: 9),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Зураг нэмэх',
                                          style: TextStyle(
                                            color: kPri,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Зурагтай нийтлэл илүү анхаарал татна',
                                          style: TextStyle(
                                            color: appMutedTextColor,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              : Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.memory(img!, fit: BoxFit.cover),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: IconButton(
                                        onPressed: () => setM(() => img = null),
                                        tooltip: 'Зургийг устгах',
                                        style: IconButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: kPri,
                                        ),
                                        icon: const Icon(
                                            Icons.delete_outline_rounded),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            backgroundColor: kPri,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          onPressed: (text.text.trim().isEmpty &&
                                      img == null) ||
                                  isSubmitting
                              ? null
                              : () async {
                                  setM(() => isSubmitting = true);
                                  try {
                                    await app.createPost(
                                      text: text.text.trim(),
                                      category: category,
                                      image: img,
                                    );
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  } on Exception catch (error) {
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('$error')),
                                      );
                                    }
                                  } finally {
                                    if (ctx.mounted) {
                                      setM(() => isSubmitting = false);
                                    }
                                  }
                                },
                          icon: isSubmitting
                              ? const SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 17),
                          label: Text(
                              isSubmitting ? 'Нийтэлж байна...' : 'Нийтлэх'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
