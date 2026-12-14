import 'package:flutter/material.dart';
import 'chat_page.dart';
import 'models.dart';

class StudentProfilePage extends StatelessWidget {
  final User user;

  const StudentProfilePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final items = app.items
              .where(
                  (item) => item.owner != null && item.owner!.code == user.code)
              .toList();
          final posts =
              app.posts.where((post) => post.author.code == user.code).toList();
          final hasStudentCode = !user.code.startsWith('remote-');
          final canMessage = hasStudentCode && user.code != app.me?.code;

          return Scaffold(
            appBar: AppBar(title: const Text('Оюутны профайл')),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SnowfallBanner(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kInk, kPri],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      avatar(user, r: 42, showOnline: true),
                      const SizedBox(height: 12),
                      Text(
                        user.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 9,
                            color: user.isOnline == true
                                ? const Color(0xFF21C573)
                                : Colors.white54,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            user.isOnline == null
                                ? (app.presenceError == null
                                    ? 'Идэвхийн төлөв шалгаж байна'
                                    : 'Идэвхийн төлөв тодорхойгүй')
                                : user.isOnline!
                                    ? 'Идэвхтэй'
                                    : 'Идэвхгүй',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      if (user.faculty.isNotEmpty)
                        Text(
                          user.faculty,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      if (hasStudentCode)
                        Text(
                          '${user.year}-р курс · ${user.code}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      if (user.bio.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          user.bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ],
                  ),
                ),
                if (canMessage)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: cardBox(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Холбогдох',
                            style: TextStyle(
                              color: kInk,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Тухайн оюутантай хувийн чатаар ярилцаарай.',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: kAcc,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatPage(user),
                                ),
                              ),
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('Чат бичих'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _ProfileCount(count: items.length, label: 'Зар'),
                    const SizedBox(width: 12),
                    _ProfileCount(count: posts.length, label: 'Нийтлэл'),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Нийтлэлүүд',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kInk,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                if (posts.isEmpty)
                  const _EmptyProfileSection(text: 'Одоогоор нийтлэл алга')
                else
                  for (final post in posts)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: cardBox(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.text.isEmpty ? 'Зурагтай нийтлэл' : post.text,
                          ),
                          if (post.img != null || post.imageUrl != null) ...[
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: post.img != null
                                  ? Image.memory(
                                      post.img!,
                                      width: double.infinity,
                                      height: 190,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.network(
                                      post.imageUrl!,
                                      width: double.infinity,
                                      height: 190,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        height: 110,
                                        color: kSoft,
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.broken_image_outlined,
                                          color: kPri,
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ],
                      ),
                    ),
                const SizedBox(height: 12),
                Text(
                  'Зарууд',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kInk,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                if (items.isEmpty)
                  const _EmptyProfileSection(text: 'Одоогоор зар алга')
                else
                  for (final item in items)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: cardBox(),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: kSoft,
                          child: Text(item.category.label.substring(0, 1)),
                        ),
                        title: Text(item.name),
                        subtitle: Text(item.price),
                      ),
                    ),
              ],
            ),
          );
        },
      );
}

class _ProfileCount extends StatelessWidget {
  final int count;
  final String label;

  const _ProfileCount({required this.count, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: cardBox(),
          child: Column(
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  color: kDark,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label, style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      );
}

class _EmptyProfileSection extends StatelessWidget {
  final String text;

  const _EmptyProfileSection({required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: cardBox(),
        child: Text(text, style: const TextStyle(color: Colors.black54)),
      );
}
