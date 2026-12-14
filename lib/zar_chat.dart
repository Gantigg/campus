import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'chat_page.dart' as direct_chat;
import 'models.dart';
import 'student_profile.dart';

// ===== ЗАР =====
Widget itemPic(Item it, double h, double emoji) => Container(
      height: h,
      width: double.infinity,
      color: appSoftColor,
      alignment: Alignment.center,
      child: it.img != null
          ? Image.memory(it.img!,
              height: h, width: double.infinity, fit: BoxFit.cover)
          : it.imageUrl != null
              ? Image.network(it.imageUrl!,
                  height: h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Text(
                      it.emoji.isEmpty ? '🛍️' : it.emoji,
                      style: TextStyle(fontSize: emoji)))
              : Text(it.emoji.isEmpty ? '🛍️' : it.emoji,
                  style: TextStyle(fontSize: emoji)),
    );

class MarketTab extends StatefulWidget {
  const MarketTab({super.key});
  @override
  State<MarketTab> createState() => _MarketTabState();
}

class _MarketTabState extends State<MarketTab> {
  Kind? filter;
  ItemCategory? categoryFilter;
  String q = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(app.loadItems());
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) {
          final shown = app.items
              .where((i) =>
                  (filter == null || i.kind == filter) &&
                  (categoryFilter == null || i.category == categoryFilter) &&
                  (i.name.toLowerCase().contains(q.toLowerCase()) ||
                      i.desc.toLowerCase().contains(q.toLowerCase()) ||
                      i.category.label
                          .toLowerCase()
                          .contains(q.toLowerCase()) ||
                      i.kind.label.toLowerCase().contains(q.toLowerCase())))
              .toList();
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SnowfallBanner(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
                              'Солилцоо, зарууд',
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
                              color: kPri,
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/mandakh_logo_white.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Хэрэгцээтэй бараа, номоо хялбар хайгаарай',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 12),
                      SearchBar(
                        hintText: 'Зар хайх...',
                        hintStyle: const WidgetStatePropertyAll(
                            TextStyle(color: Colors.white70)),
                        textStyle: const WidgetStatePropertyAll(
                            TextStyle(color: Colors.white)),
                        elevation: const WidgetStatePropertyAll(0),
                        backgroundColor:
                            const WidgetStatePropertyAll(Color(0x33FFFFFF)),
                        leading: const Icon(Icons.search, color: Colors.white),
                        onChanged: (v) => setState(() => q = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(spacing: 8, children: [
                    FilterChip(
                        label: const Text('Бүгд'),
                        selected: filter == null,
                        selectedColor: appAccentColor,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                            color: filter == null ? Colors.white : appTextColor,
                            fontWeight: FontWeight.w700),
                        onSelected: (_) => setState(() => filter = null)),
                    for (final k in Kind.values)
                      FilterChip(
                          label: Text(k.label),
                          selected: filter == k,
                          selectedColor: appAccentColor,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                              color: filter == k ? Colors.white : appTextColor,
                              fontWeight: FontWeight.w700),
                          onSelected: (_) => setState(() => filter = k)),
                  ]),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('Бүх ангилал'),
                            selected: categoryFilter == null,
                            selectedColor: kSoft,
                            onSelected: (_) =>
                                setState(() => categoryFilter = null),
                          ),
                        ),
                        for (final category in ItemCategory.values
                            .where((value) => value != ItemCategory.all))
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(category.label),
                              selected: categoryFilter == category,
                              selectedColor: kSoft,
                              onSelected: (_) =>
                                  setState(() => categoryFilter = category),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    child: app.itemsLoading
                        ? const Center(child: CircularProgressIndicator())
                        : app.itemsError != null
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.wifi_off,
                                        size: 36, color: kPri),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Backend-тэй холбогдож чадсангүй.\n${app.itemsError}',
                                      textAlign: TextAlign.center,
                                    ),
                                    TextButton.icon(
                                      onPressed: () =>
                                          unawaited(app.loadItems(force: true)),
                                      icon: const Icon(Icons.refresh),
                                      label: const Text('Дахин оролдох'),
                                    ),
                                  ],
                                ),
                              )
                            : shown.isEmpty
                                ? const Center(child: Text('Зар олдсонгүй 🔍'))
                                : GridView.builder(
                                    itemCount: shown.length,
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                            maxCrossAxisExtent: 240,
                                            mainAxisSpacing: 12,
                                            crossAxisSpacing: 12,
                                            childAspectRatio: .78),
                                    itemBuilder: (c, i) =>
                                        itemCard(c, shown[i]),
                                  ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}

Widget itemCard(BuildContext c, Item it) => InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () =>
          Navigator.push(c, MaterialPageRoute(builder: (_) => ItemPage(it))),
      child: Container(
        decoration: cardBox(),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            itemPic(it, 100, 46),
            Positioned(
                left: 8,
                top: 8,
                child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                        color: appSurfaceColor,
                        borderRadius: BorderRadius.circular(99)),
                    child: Text(it.kind.label,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: it.kind.color)))),
            if (app.favs.contains(it))
              Positioned(
                  right: 8,
                  top: 8,
                  child: Icon(Icons.favorite, color: appAccentColor, size: 20)),
          ]),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(it.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: appSoftColor,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          it.category.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 9,
                              color: appTextColor,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      key: ValueKey(
                        'market-owner-${it.backendId ?? it.hashCode}',
                      ),
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => Navigator.push(
                        c,
                        MaterialPageRoute(
                          builder: (_) => StudentProfilePage(user: it.owner),
                        ),
                      ),
                      child: Row(
                        children: [
                          avatar(it.owner, r: 10),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              it.owner.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: appMutedTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(it.price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: appAccentColor,
                            fontWeight: FontWeight.w800)),
                  ]),
            ),
          ),
        ]),
      ),
    );

class ItemPage extends StatelessWidget {
  final Item it;
  const ItemPage(this.it, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          final mine = it.owner == app.me, fav = app.favs.contains(it);
          return Scaffold(
            appBar: AppBar(title: const Text('Зарын дэлгэрэнгүй'), actions: [
              if (!mine)
                IconButton(
                    icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                        color: fav ? appAccentColor : null),
                    onPressed: () {
                      fav ? app.favs.remove(it) : app.favs.add(it);
                      app.change();
                    }),
              if (mine)
                IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      try {
                        await app.deleteListing(it);
                        if (c.mounted) Navigator.pop(c);
                      } on Exception catch (error) {
                        if (c.mounted) {
                          ScaffoldMessenger.of(c).showSnackBar(
                            SnackBar(content: Text(error.toString())),
                          );
                        }
                      }
                    }),
            ]),
            body: ListView(padding: const EdgeInsets.all(18), children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: itemPic(it, 220, 90)),
              const SizedBox(height: 16),
              Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                      label: Text(it.kind.label),
                      labelStyle: TextStyle(
                          color: it.kind.color, fontWeight: FontWeight.w700))),
              Text(it.name,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800)),
              Text(it.price,
                  style: TextStyle(
                      fontSize: 20,
                      color: appAccentColor,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(it.desc.isEmpty ? 'Тайлбар байхгүй' : it.desc),
              const Divider(height: 32),
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: avatar(it.owner),
                  title: Text(it.owner.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle:
                      Text('${it.owner.faculty} ·${it.owner.year}-р курс'),
                  onTap: () => Navigator.push(
                        c,
                        MaterialPageRoute(
                          builder: (_) => StudentProfilePage(user: it.owner),
                        ),
                      )),
              const SizedBox(height: 10),
              if (!mine)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: kAcc),
                  onPressed: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                      builder: (_) => direct_chat.ChatPage(it.owner),
                    ),
                  ),
                  icon: const Icon(Icons.chat),
                  label: const Text('Мессеж бичих'),
                ),
            ]),
          );
        },
      );
}

// ===== ЧАТ =====
class ChatsTab extends StatefulWidget {
  const ChatsTab({super.key});

  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  final _studentSearchController = TextEditingController();
  Timer? _studentSearchDebounce;
  String _studentQuery = '';

  void _onStudentQueryChanged(String value) {
    setState(() => _studentQuery = value);
    _studentSearchDebounce?.cancel();
    app.clearStudentSearchResults();

    final query = value.trim();
    if (query.length >= 2) {
      _studentSearchDebounce = Timer(
        const Duration(milliseconds: 350),
        () {
          if (mounted && _studentQuery.trim() == query) {
            unawaited(app.searchStudents(query));
          }
        },
      );
    }
  }

  @override
  void dispose() {
    _studentSearchDebounce?.cancel();
    _studentSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          final isWidgetTest =
              WidgetsBinding.instance.runtimeType.toString().contains(
                    'TestWidgets',
                  );
          final students = app.users.values.where((student) {
            if (student.code == app.me?.code) return false;
            final query = _studentQuery.trim().toLowerCase();
            return student.name.toLowerCase().contains(query) ||
                student.code.toLowerCase().contains(query) ||
                student.faculty.toLowerCase().contains(query);
          }).toList()
            ..sort((first, second) => first.name.compareTo(second.name));

          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SnowfallBanner(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [kInk, kPri],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(26)),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Мессеж',
                              style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Оюутнуудтайгаа шууд холбогдоорой',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: kPri,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/mandakh_logo_white.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SearchBar(
                    key: const ValueKey('chat-student-search'),
                    controller: _studentSearchController,
                    hintText: 'Оюутан хайх...',
                    leading: const Icon(Icons.person_search_rounded),
                    onChanged: _onStudentQueryChanged,
                    trailing: _studentQuery.isEmpty
                        ? null
                        : [
                            IconButton(
                              tooltip: 'Хайлтыг арилгах',
                              onPressed: () {
                                _studentSearchController.clear();
                                _onStudentQueryChanged('');
                              },
                              icon: const Icon(Icons.close),
                            ),
                          ],
                    backgroundColor:
                        WidgetStatePropertyAll(appRaisedSurfaceColor),
                    elevation: const WidgetStatePropertyAll(0),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
                ),
                Expanded(
                  child: _studentQuery.trim().isNotEmpty
                      ? students.isEmpty && app.studentSearchLoading
                          ? const Center(child: CircularProgressIndicator())
                          : students.isEmpty && app.studentSearchError != null
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.wifi_off,
                                          color: kPri,
                                          size: 32,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Оюутан хайж чадсангүй\n'
                                          '${app.studentSearchError}',
                                          textAlign: TextAlign.center,
                                        ),
                                        TextButton.icon(
                                          onPressed: () => unawaited(
                                            app.searchStudents(
                                              _studentQuery.trim(),
                                            ),
                                          ),
                                          icon: const Icon(Icons.refresh),
                                          label: const Text('Дахин хайх'),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : students.isEmpty
                                  ? Center(
                                      child: Text(
                                        _studentQuery.trim().length < 2
                                            ? 'Хайхын тулд дор хаяж 2 тэмдэгт оруулна уу'
                                            : 'Оюутан олдсонгүй',
                                        style:
                                            TextStyle(color: appMutedTextColor),
                                      ),
                                    )
                                  : ListView(
                                      children: [
                                        for (final student in students)
                                          ListTile(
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
                                              style: TextStyle(
                                                  color: appMutedTextColor),
                                            ),
                                            trailing: const Icon(
                                              Icons.chat_bubble_outline_rounded,
                                            ),
                                            onTap: () => Navigator.push(
                                              c,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    direct_chat.ChatPage(
                                                        student),
                                              ),
                                            ),
                                          ),
                                      ],
                                    )
                      : app.conversationsLoading && app.chatThreads.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : app.conversationsError != null &&
                                  app.chatThreads.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Чатын жагсаалтыг ачаалж чадсангүй: '
                                          '${app.conversationsError}',
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),
                                        TextButton.icon(
                                          onPressed: () => unawaited(
                                            app.loadConversations(force: true),
                                          ),
                                          icon: const Icon(Icons.refresh),
                                          label: const Text('Дахин оролдох'),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : app.chatThreads.isEmpty
                                  ? Center(
                                      child: Text(
                                        'Оюутан хайж чат эхлүүлээрэй 💬',
                                        style:
                                            TextStyle(color: appMutedTextColor),
                                      ),
                                    )
                                  : Stack(
                                      children: [
                                        Positioned(
                                          bottom: 8,
                                          left: 0,
                                          right: 0,
                                          child: IgnorePointer(
                                            child: Opacity(
                                              opacity: 0.9,
                                              child: Center(
                                                child: SizedBox(
                                                  width: 220,
                                                  height: 220,
                                                  child: Lottie.asset(
                                                    'assets/Merry Christmas.json',
                                                    key: const ValueKey(
                                                      'chat-list-christmas-lottie',
                                                    ),
                                                    fit: BoxFit.contain,
                                                    repeat: true,
                                                    animate: !isWidgetTest,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        ListView(
                                          children: [
                                            for (final thread
                                                in app.chatThreads)
                                              ListTile(
                                                leading: avatar(thread.other),
                                                title: Text(
                                                  thread.other.name,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                subtitle: Text(
                                                  thread.lastMessage,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                onTap: () => Navigator.push(
                                                  c,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        direct_chat.ChatPage(
                                                      thread.other,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                ),
              ],
            ),
          );
        },
      );
}
