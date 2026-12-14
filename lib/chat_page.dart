import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'models.dart';

class ChatPage extends StatefulWidget {
  final User other;
  const ChatPage(this.other, {super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _textController = TextEditingController();
  final _messagesController = ScrollController();
  Timer? _pollTimer;
  String? _error;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _refreshMessages();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _refreshMessages(),
    );
  }

  Future<void> _refreshMessages() async {
    final previousCount = app.chats[widget.other.code]?.length ?? 0;
    try {
      await app.loadMessages(widget.other, force: true);
      final currentCount = app.chats[widget.other.code]?.length ?? 0;
      if (currentCount > previousCount) _scrollToLatest();
      if (mounted && _error != null) setState(() => _error = null);
    } on Exception catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_messagesController.hasClients) return;
      _messagesController.animateTo(
        _messagesController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage() async {
    final message = _textController.text.trim();
    if (message.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await app.sendMessage(widget.other, message);
      _textController.clear();
      _scrollToLatest();
      if (mounted) setState(() => _error = null);
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _textController.dispose();
    _messagesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWidgetTest =
        WidgetsBinding.instance.runtimeType.toString().contains('TestWidgets');
    final pageColor =
        isDark ? const Color(0xFF171116) : const Color(0xFFFFF7F9);
    final surfaceColor =
        isDark ? const Color(0xFF261C21) : const Color(0xFFFFFFFF);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF806F74);

    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final messages = app.chats[widget.other.code] ?? [];
        return Scaffold(
          backgroundColor: pageColor,
          appBar: AppBar(
            backgroundColor: surfaceColor,
            foregroundColor: isDark ? Colors.white : kInk,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              tooltip: 'Буцах',
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                avatar(widget.other, r: 21, showOnline: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.other.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (widget.other.isOnline != null) ...[
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: widget.other.isOnline!
                                    ? const Color(0xFF27AE70)
                                    : mutedColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            widget.other.isOnline == true
                                ? 'Идэвхтэй'
                                : widget.other.isOnline == false
                                    ? 'Идэвхгүй'
                                    : 'Төлөв шалгаж байна',
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                thickness: 1,
                color: isDark ? Colors.white10 : kSoft,
              ),
            ),
          ),
          body: Column(
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF3A242D)
                          : const Color(0xFFFFECEF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          color: kPri,
                          size: 19,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            _error!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: mutedColor, fontSize: 13),
                          ),
                        ),
                        TextButton(
                          onPressed: _refreshMessages,
                          child: const Text('Дахин'),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned(
                      right: 12,
                      bottom: 8,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.62,
                          child: SizedBox(
                            key: const ValueKey('chat-santa-size'),
                            width: 104,
                            height: 104,
                            child: Lottie.asset(
                              'assets/Santa Swing.json',
                              key: const ValueKey('chat-santa-lottie'),
                              fit: BoxFit.contain,
                              repeat: true,
                              animate: !isWidgetTest,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: messages.isEmpty
                          ? _EmptyChat(isDark: isDark, mutedColor: mutedColor)
                          : ListView.builder(
                              controller: _messagesController,
                              padding:
                                  const EdgeInsets.fromLTRB(16, 14, 16, 20),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final message = messages[index];
                                final previousIsMine = index > 0 &&
                                    messages[index - 1].mine == message.mine;
                                final nextIsMine = index + 1 <
                                        messages.length &&
                                    messages[index + 1].mine == message.mine;
                                final isMine = message.mine;
                                final bubbleRadius = BorderRadius.only(
                                  topLeft: const Radius.circular(20),
                                  topRight: const Radius.circular(20),
                                  bottomLeft: Radius.circular(isMine ? 20 : 6),
                                  bottomRight: Radius.circular(isMine ? 6 : 20),
                                );

                                return Padding(
                                  padding: EdgeInsets.only(
                                    top: previousIsMine ? 3 : 12,
                                    bottom: nextIsMine ? 0 : 3,
                                  ),
                                  child: Align(
                                    alignment: isMine
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth:
                                            MediaQuery.of(context).size.width *
                                                .78,
                                      ),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: isMine ? null : surfaceColor,
                                          gradient: isMine
                                              ? const LinearGradient(
                                                  colors: [kPri, kAcc],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                )
                                              : null,
                                          borderRadius: bubbleRadius,
                                          border: isMine
                                              ? null
                                              : Border.all(
                                                  color: isDark
                                                      ? Colors.white10
                                                      : const Color(
                                                          0xFFF1DCE2,
                                                        ),
                                                ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: isMine
                                                  ? kPri.withValues(alpha: .12)
                                                  : Colors.black.withValues(
                                                      alpha:
                                                          isDark ? .08 : .025,
                                                    ),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            14,
                                            10,
                                            14,
                                            8,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                message.text,
                                                style: TextStyle(
                                                  color: isMine
                                                      ? Colors.white
                                                      : isDark
                                                          ? Colors.white
                                                          : kInk,
                                                  fontSize: 15,
                                                  height: 1.35,
                                                ),
                                              ),
                                              if (message.createdAt !=
                                                  null) ...[
                                                const SizedBox(height: 3),
                                                Text(
                                                  _formatTime(
                                                    message.createdAt!,
                                                  ),
                                                  style: TextStyle(
                                                    color: isMine
                                                        ? Colors.white70
                                                        : mutedColor,
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    border: Border(
                      top: BorderSide(
                        color: isDark ? Colors.white10 : kSoft,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: 'Мессеж бичих...',
                            hintStyle: TextStyle(color: mutedColor),
                            filled: true,
                            fillColor: pageColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white10 : kSoft,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: const BorderSide(
                                color: kAcc,
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: FilledButton(
                          onPressed: _sending ? null : _sendMessage,
                          style: FilledButton.styleFrom(
                            backgroundColor: kPri,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            shape: const CircleBorder(),
                          ),
                          child: _sending
                              ? const SizedBox(
                                  width: 19,
                                  height: 19,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _formatTime(DateTime time) {
  final localTime = time.toLocal();
  final hour = localTime.hour.toString().padLeft(2, '0');
  final minute = localTime.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

class _EmptyChat extends StatelessWidget {
  final bool isDark;
  final Color mutedColor;

  const _EmptyChat({required this.isDark, required this.mutedColor});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3A242D) : kSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: kPri,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Яриагаа эхлүүлээрэй',
                style: TextStyle(
                  color: isDark ? Colors.white : kInk,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Сайн уу гэж бичээд мэндчилээрэй.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedColor, height: 1.4),
              ),
            ],
          ),
        ),
      );
}
