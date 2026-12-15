import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'models.dart';
import 'zar_chat.dart';

enum _ProfileMenuAction { edit, toggleTheme, logout }

PopupMenuItem<_ProfileMenuAction> _profileMenuItem({
  required _ProfileMenuAction action,
  required IconData icon,
  required String title,
  required String subtitle,
  Widget? trailing,
  bool destructive = false,
}) =>
    PopupMenuItem(
      key: action == _ProfileMenuAction.toggleTheme
          ? const ValueKey('profile-theme-menu-item')
          : null,
      value: action,
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: SizedBox(
        width: 224,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: destructive
                    ? (app.isDarkMode
                        ? const Color(0xFF4A2933)
                        : const Color(0xFFF9E5E8))
                    : appSoftColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: destructive
                    ? (app.isDarkMode
                        ? const Color(0xFFEF9AA7)
                        : const Color(0xFFB63F55))
                    : appAccentColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: appTextColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(color: appMutedTextColor, fontSize: 11),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _sectionSearchController = TextEditingController();
  String selectedTab = 'mine';
  String _sectionQuery = '';

  @override
  void dispose() {
    _sectionSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          final u = app.me!;
          final isWidgetTest = WidgetsBinding.instance.runtimeType
              .toString()
              .contains('TestWidgets');
          final mine = app.items
              .where((i) => i.owner != null && i.owner!.code == u.code)
              .toList();
          final saved = app.favs
              .where((i) => i.owner != null && i.owner!.code != u.code)
              .toList();
          final savedJobIndices = <int>[
            for (var index = 0; index < jobs.length; index++)
              if (app.saved.contains(jobs[index].id)) index,
          ];
          final myPosts =
              app.posts.where((p) => p.author.code == u.code).toList();
          final query = _sectionQuery.trim().toLowerCase();
          bool matchesItem(Item item) =>
              query.isEmpty ||
              item.name.toLowerCase().contains(query) ||
              item.desc.toLowerCase().contains(query) ||
              item.price.toLowerCase().contains(query);
          bool matchesJob(Job job) =>
              query.isEmpty ||
              job.title.toLowerCase().contains(query) ||
              job.company.toLowerCase().contains(query) ||
              job.pay.toLowerCase().contains(query) ||
              job.category.toLowerCase().contains(query);
          final visibleMine = mine.where(matchesItem).toList();
          final visibleSaved = saved.where(matchesItem).toList();
          final visibleSavedJobs = savedJobIndices
              .where((index) => matchesJob(jobs[index]))
              .toList();
          final visiblePosts = myPosts
              .where((post) =>
                  query.isEmpty ||
                  post.text.toLowerCase().contains(query) ||
                  post.category.toLowerCase().contains(query))
              .toList();
          Widget stat(String count, String label, IconData icon, String key) =>
              Expanded(
                child: Column(
                  children: [
                    Container(
                      key: ValueKey(key),
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: appSoftColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: appAccentColor, size: 25),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      count,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: appTextColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: appMutedTextColor,
                      ),
                    ),
                  ],
                ),
              );
          Widget row(Item i, String sub) => ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                leading: CircleAvatar(
                  backgroundColor: appSoftColor,
                  radius: 25,
                  backgroundImage: i.img != null
                      ? MemoryImage(i.img!)
                      : i.imageUrl != null
                          ? NetworkImage(i.imageUrl!)
                          : null,
                  child: i.img == null && i.imageUrl == null
                      ? Text(i.emoji.isEmpty ? '📦' : i.emoji)
                      : null,
                ),
                title: Text(
                  i.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: appTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: appMutedTextColor),
                ),
                onTap: () => Navigator.push(
                  c,
                  MaterialPageRoute(builder: (_) => ItemPage(i)),
                ),
              );
          Widget itemCard(Item item, String subtitle) => Container(
                margin: const EdgeInsets.only(bottom: 9),
                decoration: cardBox(),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent,
                  child: row(item, subtitle),
                ),
              );
          Widget savedJobCard(int index) {
            final job = jobs[index];
            return Container(
              key: ValueKey('profile-saved-job-$index'),
              margin: const EdgeInsets.only(bottom: 9),
              decoration: cardBox(),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                leading: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: appSoftColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    Icons.work_outline_rounded,
                    color: appAccentColor,
                  ),
                ),
                title: Text(
                  job.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: appTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${job.category} · ${job.company} · ${job.pay}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: appMutedTextColor),
                ),
                trailing: IconButton(
                  key: ValueKey('profile-remove-saved-job-$index'),
                  tooltip: 'Хадгалснаас хасах',
                  onPressed: () async {
                    try {
                      await app.setJobSaved(job.id, false);
                    } on Exception catch (error) {
                      if (c.mounted) {
                        ScaffoldMessenger.of(c).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Хадгалсан зараас хасаж чадсангүй: $error',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  icon: Icon(
                    Icons.bookmark_remove_outlined,
                    color: appAccentColor,
                  ),
                ),
              ),
            );
          }

          String sectionHint = switch (selectedTab) {
            'mine' => 'Зараа хайх...',
            'posts' => 'Нийтлэл хайх...',
            _ => 'Хадгалсан зараас хайх...',
          };
          Widget sectionTab({
            required String tab,
            required String label,
            required IconData icon,
            Key? key,
            Key? labelKey,
          }) =>
              Expanded(
                child: InkWell(
                  key: key,
                  borderRadius: BorderRadius.circular(13),
                  onTap: () {
                    setState(() {
                      selectedTab = tab;
                      _sectionQuery = '';
                      _sectionSearchController.clear();
                    });
                  },
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selectedTab == tab
                          ? appAccentColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icon,
                            size: 16,
                            color: selectedTab == tab
                                ? Colors.white
                                : appMutedTextColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            label,
                            key: labelKey,
                            style: TextStyle(
                              color: selectedTab == tab
                                  ? Colors.white
                                  : appMutedTextColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              SnowfallBanner(
                decoration: gradient,
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.of(c).padding.top + 20,
                  20,
                  30,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 48,
                      right: 4,
                      child: IgnorePointer(
                        child: SizedBox(
                          key: const ValueKey('profile-santa-size'),
                          width: 168,
                          height: 168,
                          child: Lottie.asset(
                            'assets/Santa Swing.json',
                            key: const ValueKey('profile-santa-lottie'),
                            fit: BoxFit.contain,
                            repeat: true,
                            animate: !isWidgetTest,
                          ),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: Container(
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
                                key: const ValueKey(
                                    'mandakh-white-logo-profile'),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 108,
                          height: 108,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFFFFD4E1),
                                appAccentColor,
                                const Color(0xFFFFE6EC),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(45),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(child: avatar(u, r: 46)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          u.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          u.role == 'student'
                              ? '${u.faculty} · ${u.year}-р курс · ${u.code}'
                              : (u.faculty.isEmpty
                                  ? u.code
                                  : '${u.faculty} · ${u.code}'),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            u.roleLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (u.bio.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              u.bio,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: PopupMenuButton<_ProfileMenuAction>(
                        tooltip: 'Профайлын сонголтууд',
                        color: appSurfaceColor,
                        surfaceTintColor: Colors.transparent,
                        elevation: 14,
                        shadowColor: Colors.black26,
                        offset: const Offset(0, 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: appSoftColor),
                        ),
                        icon:
                            const Icon(Icons.menu_rounded, color: Colors.white),
                        onSelected: (action) {
                          if (action == _ProfileMenuAction.edit) {
                            editProfile(c);
                          } else if (action == _ProfileMenuAction.toggleTheme) {
                            app.toggleTheme();
                          } else {
                            app.logout();
                          }
                        },
                        itemBuilder: (context) => [
                          _profileMenuItem(
                            action: _ProfileMenuAction.edit,
                            icon: Icons.edit_rounded,
                            title: 'Профайл засах',
                            subtitle: 'Зураг, нэр, мэдээллээ шинэчлэх',
                          ),
                          const PopupMenuDivider(height: 1),
                          _profileMenuItem(
                            action: _ProfileMenuAction.toggleTheme,
                            icon: app.isDarkMode
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            title: 'Бараан горим',
                            subtitle:
                                app.isDarkMode ? 'Асаалттай' : 'Унтраалттай',
                            trailing: Icon(
                              app.isDarkMode
                                  ? Icons.toggle_on_rounded
                                  : Icons.toggle_off_rounded,
                              color: appAccentColor,
                              size: 32,
                            ),
                          ),
                          const PopupMenuDivider(height: 1),
                          _profileMenuItem(
                            action: _ProfileMenuAction.logout,
                            icon: Icons.logout_rounded,
                            title: 'Гарах',
                            subtitle: 'Бүртгэлээс гарах',
                            destructive: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.all(16),
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                decoration: cardBox(),
                child: Row(
                  children: [
                    stat(
                      '${mine.length}',
                      'Миний зар',
                      Icons.storefront_outlined,
                      'profile-stat-mine',
                    ),
                    Container(width: 1, height: 62, color: appSoftColor),
                    stat(
                      '${saved.length + savedJobIndices.length}',
                      'Хадгалсан',
                      Icons.bookmark_border_rounded,
                      'profile-stat-saved',
                    ),
                    Container(width: 1, height: 62, color: appSoftColor),
                    stat(
                      '${myPosts.length}',
                      'Нийтлэл',
                      Icons.article_outlined,
                      'profile-stat-posts',
                    ),
                  ],
                ),
              ),
              _RotatingQuoteCard(userName: u.name),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: appSoftColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          sectionTab(
                            tab: 'mine',
                            label: 'Зарууд',
                            icon: Icons.storefront_outlined,
                          ),
                          sectionTab(
                            tab: 'posts',
                            label: 'Нийтлэл',
                            icon: Icons.article_outlined,
                            key: const ValueKey('profile-tab-posts'),
                            labelKey: const ValueKey('profile-posts-label'),
                          ),
                          sectionTab(
                            tab: 'saved',
                            label: 'Хадгалсан',
                            icon: Icons.bookmark_border_rounded,
                            key: const ValueKey('profile-tab-saved'),
                            labelKey: const ValueKey('profile-saved-label'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SearchBar(
                      key: const ValueKey('profile-section-search'),
                      controller: _sectionSearchController,
                      hintText: sectionHint,
                      leading: const Icon(Icons.search_rounded),
                      onChanged: (value) =>
                          setState(() => _sectionQuery = value),
                      backgroundColor:
                          WidgetStatePropertyAll(appRaisedSurfaceColor),
                      elevation: const WidgetStatePropertyAll(0),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 14),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (selectedTab == 'mine' &&
                        app.itemsLoading &&
                        app.items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(28),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (selectedTab == 'mine' && app.itemsError != null)
                      _ProfileLoadError(
                        message: app.itemsError!,
                        onRetry: () => unawaited(app.loadItems(force: true)),
                      ),
                    if (selectedTab == 'mine' &&
                        !app.itemsLoading &&
                        app.itemsError == null &&
                        visibleMine.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(20, 36, 20, 28),
                        decoration: cardBox(),
                        child: Column(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: const BoxDecoration(
                                color: kSoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.storefront_outlined,
                                color: kPri,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              mine.isEmpty
                                  ? 'Одоогоор зар алга'
                                  : 'Хайлтаар зар олдсонгүй',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: appTextColor,
                              ),
                            ),
                            if (mine.isEmpty && query.isEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Хэрэглэхээ больсон зүйлээ зарж эхлүүлээрэй',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: appMutedTextColor),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: kPri,
                                  minimumSize: const Size(220, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () => addItemSheet(c),
                                icon: const Icon(Icons.add),
                                label: const Text('Анхны зар нэмэх'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (selectedTab == 'mine')
                      for (final i in visibleMine) itemCard(i, i.price),
                    if (selectedTab == 'posts' &&
                        app.postsLoading &&
                        app.posts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(28),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (selectedTab == 'posts' && app.postsError != null)
                      _ProfileLoadError(
                        message: app.postsError!,
                        onRetry: () => unawaited(app.loadPosts(force: true)),
                      ),
                    if (selectedTab == 'posts' &&
                        !app.postsLoading &&
                        app.postsError == null &&
                        visiblePosts.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: cardBox(),
                        child: Column(
                          children: [
                            Icon(
                              Icons.article_outlined,
                              color: appAccentColor,
                              size: 30,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              myPosts.isEmpty
                                  ? 'Нийтлэл байхгүй'
                                  : 'Хайлтаар нийтлэл олдсонгүй',
                              style: TextStyle(
                                color: appTextColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (selectedTab == 'posts')
                      for (final post in visiblePosts)
                        Container(
                          margin: const EdgeInsets.only(bottom: 9),
                          decoration: cardBox(),
                          clipBehavior: Clip.antiAlias,
                          child: Material(
                            color: Colors.transparent,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 3,
                              ),
                              leading: CircleAvatar(
                                radius: 25,
                                backgroundColor: appSoftColor,
                                backgroundImage: post.img != null
                                    ? MemoryImage(post.img!)
                                    : post.imageUrl != null
                                        ? NetworkImage(post.imageUrl!)
                                        : null,
                                child: post.img == null && post.imageUrl == null
                                    ? Icon(
                                        Icons.article_outlined,
                                        color: appAccentColor,
                                      )
                                    : null,
                              ),
                              title: Text(
                                post.text.isEmpty
                                    ? '${post.category} нийтлэл'
                                    : post.text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: appTextColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${post.category} · ${post.likeCount} ♡ · '
                                '${post.comments.length} сэтгэгдэл',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: appMutedTextColor),
                              ),
                            ),
                          ),
                        ),
                    if (selectedTab == 'saved' &&
                        ((app.itemsLoading &&
                                app.items.isEmpty &&
                                visibleSaved.isEmpty) ||
                            app.savedJobsLoading) &&
                        savedJobIndices.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(28),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (selectedTab == 'saved' && app.itemsError != null)
                      _ProfileLoadError(
                        message: app.itemsError!,
                        onRetry: () => unawaited(app.loadItems(force: true)),
                      ),
                    if (selectedTab == 'saved' && app.savedJobsError != null)
                      _ProfileLoadError(
                        message: app.savedJobsError!,
                        onRetry: () => unawaited(
                          app.loadSavedJobs(force: true),
                        ),
                      ),
                    if (selectedTab == 'saved' &&
                        !app.itemsLoading &&
                        !app.savedJobsLoading &&
                        app.itemsError == null &&
                        app.savedJobsError == null &&
                        visibleSaved.isEmpty &&
                        visibleSavedJobs.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: cardBox(),
                        child: Column(
                          children: [
                            Icon(
                              Icons.bookmark_border_rounded,
                              color: appAccentColor,
                              size: 30,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              saved.isEmpty && savedJobIndices.isEmpty
                                  ? 'Хадгалсан зар алга'
                                  : 'Хайлтаар зар олдсонгүй',
                              style: TextStyle(
                                color: appTextColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (selectedTab == 'saved')
                      for (final index in visibleSavedJobs) savedJobCard(index),
                    if (selectedTab == 'saved')
                      for (final i in visibleSaved)
                        itemCard(i, '${i.owner.name} · ${i.price}'),
                  ],
                ),
              ),
            ],
          );
        },
      );
}

class _ProfileLoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ProfileLoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              'Мэдээлэл ачаалж чадсангүй\n$message',
              textAlign: TextAlign.center,
            ),
            TextButton(onPressed: onRetry, child: const Text('Дахин оролдох')),
          ],
        ),
      );
}

class _RotatingQuoteCard extends StatefulWidget {
  const _RotatingQuoteCard({required this.userName});

  final String userName;

  @override
  State<_RotatingQuoteCard> createState() => _RotatingQuoteCardState();
}

class _RotatingQuoteCardState extends State<_RotatingQuoteCard> {
  late int _quoteIndex;
  Timer? _quoteTimer;

  @override
  void initState() {
    super.initState();
    _quoteIndex = app.quoteIdx % quotes.length;
    _quoteTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      setState(() {
        _quoteIndex = (_quoteIndex + 1) % quotes.length;
        app.quoteIdx = _quoteIndex;
      });
    });
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: app.isDarkMode
                ? const [Color(0xFF422331), Color(0xFF824058)]
                : const [kDeep, kAcc],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '💌 ${widget.userName}, чамд зориулав',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            AnimatedSwitcher(
              key: const ValueKey('profile-quote-switcher'),
              duration: const Duration(milliseconds: 650),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0, 0.18),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: Text(
                quotes[_quoteIndex],
                key: ValueKey('profile-quote-$_quoteIndex'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}

void editProfile(BuildContext context) {
  final u = app.me!;
  final name = TextEditingController(text: u.name);
  final bio = TextEditingController(text: u.bio);
  final customFaculty = TextEditingController(
    text: studentDepartmentOptions.contains(u.faculty) ? '' : u.faculty,
  );
  String? selectedFaculty = studentDepartmentOptions.contains(u.faculty)
      ? u.faculty
      : u.role == 'student'
          ? 'Бусад'
          : null;
  var year = u.year;
  Uint8List? img = u.img;
  var pickedNewImage = false;
  var saving = false;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setM) {
        Widget profileField({
          required String label,
          required String hint,
          required IconData icon,
          required TextEditingController controller,
          int maxLines = 1,
        }) =>
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: appTextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                TextField(
                  controller: controller,
                  maxLines: maxLines,
                  minLines: maxLines,
                  decoration: InputDecoration(
                    hintText: hint,
                    prefixIcon: Icon(icon, color: appMutedTextColor, size: 20),
                    filled: true,
                    fillColor: appRaisedSurfaceColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: appSoftColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: appAccentColor, width: 1.5),
                    ),
                  ),
                ),
              ],
            );

        Future<void> selectImage() async {
          final selected = await pickImage();
          if (selected != null) {
            setM(() {
              img = selected;
              pickedNewImage = true;
            });
          }
        }

        return SafeArea(
          top: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.9,
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.viewInsetsOf(ctx).bottom +
                  MediaQuery.paddingOf(ctx).bottom +
                  16,
            ),
            decoration: BoxDecoration(
              color: appSurfaceColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 28,
                  offset: Offset(0, -8),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: appSoftColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Профайл засах',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: appTextColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Мэдээллээ шинэчлээрэй',
                            style: TextStyle(
                              fontSize: 13,
                              color: appMutedTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: appSoftColor,
                      borderRadius: BorderRadius.circular(13),
                      child: IconButton(
                        tooltip: 'Хаах',
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                        color: appMutedTextColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: appRaisedSurfaceColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: appSoftColor),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: selectImage,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: appSoftColor,
                              child: ClipOval(
                                child: SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: img == null
                                      ? avatar(u, r: 32)
                                      : Image.memory(img!, fit: BoxFit.cover),
                                ),
                              ),
                            ),
                            Positioned(
                              right: -2,
                              bottom: -2,
                              child: Container(
                                width: 23,
                                height: 23,
                                decoration: BoxDecoration(
                                  color: appAccentColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: appSurfaceColor,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Профайлын зураг',
                              style: TextStyle(
                                color: appTextColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Өөрийн зургаа оруулна уу',
                              style: TextStyle(
                                color: appMutedTextColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: selectImage,
                        child: Text(
                          img == null ? 'Сонгох' : 'Солих',
                          style: TextStyle(
                            color: appAccentColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                profileField(
                  label: u.role == 'student' ? 'Оюутны нэр' : 'Нэр',
                  hint: 'Нэрээ оруулна уу',
                  icon: Icons.person_outline_rounded,
                  controller: name,
                ),
                if (u.role == 'student') ...[
                  const SizedBox(height: 14),
                  Text(
                    'Мэргэжил / тэнхим',
                    style: TextStyle(
                      color: appTextColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('profile-department-dropdown'),
                    initialValue: selectedFaculty,
                    isExpanded: true,
                    hint: const Text('Мэргэжлээ сонгоно уу'),
                    dropdownColor: appSurfaceColor,
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.school_outlined,
                        color: appMutedTextColor,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: appRaisedSurfaceColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: appSoftColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(
                          color: appAccentColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                    items: studentDepartmentOptions
                        .map(
                          (department) => DropdownMenuItem(
                            value: department,
                            child: Text(
                              department,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: appTextColor),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (department) =>
                        setM(() => selectedFaculty = department),
                  ),
                  if (selectedFaculty == 'Бусад') ...[
                    const SizedBox(height: 14),
                    profileField(
                      label: 'Тэнхимийн нэр',
                      hint: 'Нэрээ оруулна уу',
                      icon: Icons.edit_outlined,
                      controller: customFaculty,
                    ),
                  ],
                ],
                const SizedBox(height: 14),
                profileField(
                  label: 'Товч мэдээлэл',
                  hint: 'Өөрийн тухай товч бичнэ үү',
                  icon: Icons.notes_rounded,
                  controller: bio,
                  maxLines: 2,
                ),
                const SizedBox(height: 18),
                Text(
                  'Курс',
                  style: TextStyle(
                    color: appTextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      backgroundColor: appRaisedSurfaceColor,
                      foregroundColor: appTextColor,
                      selectedForegroundColor: Colors.white,
                      selectedBackgroundColor: appAccentColor,
                      side: BorderSide(color: appSoftColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    segments: [
                      for (final y in [1, 2, 3, 4])
                        ButtonSegment(value: y, label: Text('$y-р курс')),
                    ],
                    selected: {year},
                    onSelectionChanged: (selection) =>
                        setM(() => year = selection.first),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    backgroundColor: appAccentColor,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          if (name.text.trim().isEmpty) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text('Нэрээ оруулна уу.'),
                              ),
                            );
                            return;
                          }
                          setM(() => saving = true);
                          try {
                            final department = selectedFaculty == null
                                ? u.faculty
                                : selectedFaculty == 'Бусад'
                                    ? customFaculty.text.trim()
                                    : selectedFaculty!.trim();
                            await app.updateProfile(
                              name: name.text.trim(),
                              department:
                                  department.isEmpty ? u.faculty : department,
                              year: year,
                              bio: bio.text.trim(),
                              image: pickedNewImage ? img : null,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                          } on Exception catch (error) {
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(error.toString())),
                              );
                            }
                          } finally {
                            if (ctx.mounted) setM(() => saving = false);
                          }
                        },
                  icon: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: const Text(
                    'Өөрчлөлтийг хадгалах',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          ),
        );
      },
    ),
  );
}
