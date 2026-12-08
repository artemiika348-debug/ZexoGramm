
import 'package:flutter/material.dart';

void main() => runApp(const ZexoGrammApp());

const bg = Color(0xFF101329);
const blue = Color(0xFF536DFF);
const purple = Color(0xFF9B5CFF);

// Пока панель разработчика выключена.
// Настоящий доступ будет защищаться серверными правами.
const bool isDeveloper = false;

class Gift {
  final String name;
  final String emoji;
  final int price;
  final String rarity;

  const Gift(this.name, this.emoji, this.price, this.rarity);
}

const gifts = [
  Gift('Звёздная коробка', '🎁', 50, 'Обычный'),
  Gift('Кристалл', '💎', 100, 'Редкий'),
  Gift('Корона', '👑', 250, 'Эпический'),
  Gift('Галактика', '🌌', 500, 'Легендарный'),
  Gift('Золотая звезда', '🌟', 1000, 'Мифический'),
  Gift('Волшебный мишка', '🧸', 150, 'Редкий'),
  Gift('Розовый букет', '💐', 200, 'Эпический'),
  Gift('Сердце', '💝', 75, 'Обычный'),
];

class ZexoGrammApp extends StatelessWidget {
  const ZexoGrammApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZexoGramm',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  int stars = 1000;

  final List<String> chats = [];
  final List<Gift> collection = [];

  void buyGift(Gift gift) {
    if (stars < gift.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Недостаточно Stars!')),
      );
      return;
    }

    setState(() {
      stars -= gift.price;
      collection.add(gift);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${gift.emoji} Подарок получен!')),
    );
  }

  void createChat() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новый чат'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Имя собеседника',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  chats.add(controller.text.trim());
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      chatsPage(),
      StarsgrammPage(
        stars: stars,
        collection: collection,
        onBuy: buyGift,
      ),
      settingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: blue,
              child: Text(
                'Z',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'ZexoGramm',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: pages[tab],
      floatingActionButton: tab == 0
          ? FloatingActionButton(
              backgroundColor: blue,
              onPressed: createChat,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF191D39),
        selectedIndex: tab,
        onDestinationSelected: (value) {
          setState(() => tab = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Чаты',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star),
            label: 'Starsgramm',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Настройки',
          ),
        ],
      ),
    );
  }

  Widget chatsPage() {
    if (chats.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined, size: 65, color: Colors.white38),
            SizedBox(height: 15),
            Text('Пока нет чатов', style: TextStyle(fontSize: 21)),
            Text('Нажми +, чтобы создать чат',
                style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: chats.length,
      itemBuilder: (context, index) => ListTile(
        leading: const CircleAvatar(
          backgroundColor: blue,
          child: Icon(Icons.person),
        ),
        title: Text(chats[index]),
        subtitle: const Text('Начни общение'),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SimpleChatPage(name: chats[index]),
            ),
          );
        },
      ),
    );
  }

  Widget settingsPage() {
    return ListView(
      children: [
        const ListTile(
          leading: Icon(Icons.person_outline),
          title: Text('Профиль'),
        ),
        const ListTile(
          leading: Icon(Icons.palette_outlined),
          title: Text('Оформление'),
        ),
        const ListTile(
          leading: Icon(Icons.notifications_outlined),
          title: Text('Уведомления'),
        ),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('О ZexoGramm'),
          subtitle: Text('Версия 1.0'),
        ),
        if (isDeveloper)
          ListTile(
            leading: const Icon(Icons.admin_panel_settings),
            title: const Text('Starsgramm Admin'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminPage(),
                ),
              );
            },
          ),
      ],
    );
  }
}

class StarsgrammPage extends StatelessWidget {
  final int stars;
  final List<Gift> collection;
  final Function(Gift) onBuy;

  const StarsgrammPage({
    super.key,
    required this.stars,
    required this.collection,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF252052), bg, Color(0xFF301D48)],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 10),
          const Text(
            '⭐ STARSGRAMM',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Мир подарков и коллекций',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [blue, purple],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text('ТВОЙ БАЛАНС',
                    style: TextStyle(letterSpacing: 2)),
                const SizedBox(height: 8),
                Text(
                  '⭐ $stars',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text('Starsgramm Stars'),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            '🎁 Магазин подарков',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gifts.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.83,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final gift = gifts[index];

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(gift.emoji, style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: 8),
                    Text(
                      gift.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      gift.rarity,
                      style: const TextStyle(
                        color: Color(0xFFC5A2FF),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => onBuy(gift),
                      style: FilledButton.styleFrom(
                        backgroundColor: blue,
                      ),
                      child: Text('⭐ ${gift.price}'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 25),
          const Text(
            '🏆 Моя коллекция',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (collection.isEmpty)
            const Text(
              'Здесь появятся твои подарки',
              style: TextStyle(color: Colors.white54),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: collection.map((gift) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(gift.emoji,
                          style: const TextStyle(fontSize: 35)),
                      Text(gift.name),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class SimpleChatPage extends StatelessWidget {
  final String name;

  const SimpleChatPage({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    final messages = <String>[];

    return StatefulBuilder(
      builder: (context, refresh) => Scaffold(
        appBar: AppBar(title: Text(name)),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: messages.map((message) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Card(
                      color: blue,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(message),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'Сообщение...',
                        contentPadding: EdgeInsets.all(14),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      if (controller.text.trim().isNotEmpty) {
                        refresh(() {
                          messages.add(controller.text.trim());
                          controller.clear();
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Starsgramm Admin')),
      body: const Center(
        child: Text(
          'Панель разработчика\\nУправление каталогом подарков',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
