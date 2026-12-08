import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const ZexoGrammApp());
}

const Color bg = Color(0xFF080D20);
const Color panel = Color(0xFF151D3B);
const Color purple = Color(0xFF805CFF);
const Color blue = Color(0xFF358BFF);

class Gift {
  final String name;
  final String emoji;
  final int price;
  final String rarity;
  final Color color;
  final bool nft;

  const Gift({
    required this.name,
    required this.emoji,
    required this.price,
    required this.rarity,
    required this.color,
    this.nft = false,
  });
}

const gifts = [
  Gift(name: 'Космическая звезда', emoji: '🌟', price: 100,
      rarity: 'Обычный', color: Colors.blue),
  Gift(name: 'Алмазное сердце', emoji: '💎', price: 250,
      rarity: 'Редкий', color: Colors.cyan),
  Gift(name: 'Золотая корона', emoji: '👑', price: 500,
      rarity: 'Эпический', color: Colors.amber),
  Gift(name: 'Магический дракон', emoji: '🐉', price: 900,
      rarity: 'Легендарный', color: Colors.deepPurple),
  Gift(name: 'Розовая роза', emoji: '🌹', price: 150,
      rarity: 'Обычный', color: Colors.pink),
  Gift(name: 'Лунный кот', emoji: '🐈', price: 350,
      rarity: 'Редкий', color: Colors.lightBlue),
  Gift(name: 'Золотой кубок', emoji: '🏆', price: 700,
      rarity: 'Эпический', color: Colors.orange),
  Gift(name: 'NFT Феникс', emoji: '🔥', price: 1500,
      rarity: 'Легендарный NFT', color: Colors.red, nft: true),
  Gift(name: 'NFT Галактика', emoji: '🌌', price: 2000,
      rarity: 'Легендарный NFT', color: purple, nft: true),
  Gift(name: 'NFT Кристалл', emoji: '🔮', price: 1200,
      rarity: 'Редкий NFT', color: Colors.teal, nft: true),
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
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 0;
  int stars = 1000;
  String username = 'Zexo User';
  String handle = '@zexouser';
  String bio = 'Добро пожаловать в ZexoGramm 💜';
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
      SnackBar(content: Text('${gift.name} добавлен в коллекцию!')),
    );
  }

  void editProfile() {
    final nameController = TextEditingController(text: username);
    final handleController = TextEditingController(text: handle);
    final bioController = TextEditingController(text: bio);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Редактировать профиль'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Имя'),
              ),
              TextField(
                controller: handleController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              TextField(
                controller: bioController,
                decoration: const InputDecoration(labelText: 'О себе'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                username = nameController.text;
                handle = handleController.text;
                bio = bioController.text;
              });
              Navigator.pop(context);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ChatsPage(username: username),
      StarsgrammPage(
        stars: stars,
        onBuy: buyGift,
      ),
      ProfilePage(
        username: username,
        handle: handle,
        bio: bio,
        collection: collection,
        onEdit: editProfile,
      ),
      SettingsPage(
        stars: stars,
        onAddStars: () {
          setState(() => stars += 500);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Добавлено 500 тестовых Stars'),
            ),
          );
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        selectedIndex: tab,
        indicatorColor: purple.withOpacity(0.25),
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Чаты',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_giftcard),
            label: 'Starsgramm',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профиль',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Настройки',
          ),
        ],
      ),
    );
  }
}

class ChatsPage extends StatelessWidget {
  final String username;
  const ChatsPage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Header(title: 'ZexoGramm'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Поиск',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.forum_outlined,
                    size: 75, color: purple),
                const SizedBox(height: 15),
                const Text('Добро пожаловать!',
                    style: TextStyle(fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Привет, $username',
                    style: const TextStyle(color: Colors.white60)),
                const SizedBox(height: 8),
                const Text('Здесь будут ваши чаты',
                    style: TextStyle(color: Colors.white54)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class StarsgrammPage extends StatelessWidget {
  final int stars;
  final Function(Gift) onBuy;

  const StarsgrammPage({
    super.key,
    required this.stars,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Header(title: '⭐ Starsgramm'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [purple, blue],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const Text('ВАШ БАЛАНС',
                    style: TextStyle(letterSpacing: 2)),
                const SizedBox(height: 8),
                Text('⭐ $stars',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    )),
                const Text('Starsgramm Stars'),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text('Магазин подарков',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.78,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: gifts.length,
            itemBuilder: (context, index) {
              final gift = gifts[index];
              return GiftCard(
                gift: gift,
                onBuy: () => onBuy(gift),
              );
            },
          ),
        ),
      ],
    );
  }
}

class GiftCard extends StatelessWidget {
  final Gift gift;
  final VoidCallback onBuy;

  const GiftCard({
    super.key,
    required this.gift,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: gift.color.withOpacity(0.55),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Text(gift.emoji,
                  style: const TextStyle(fontSize: 55)),
            ),
          ),
          Text(gift.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(gift.rarity,
              style: TextStyle(color: gift.color, fontSize: 12)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: purple,
              ),
              onPressed: onBuy,
              child: Text('⭐ ${gift.price}'),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  final String username;
  final String handle;
  final String bio;
  final List<Gift> collection;
  final VoidCallback onEdit;

  const ProfilePage({
    super.key,
    required this.username,
    required this.handle,
    required this.bio,
    required this.collection,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: Header(title: 'Профиль'),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [purple, blue],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withOpacity(0.35),
                        blurRadius: 25,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('Z',
                        style: TextStyle(
                            fontSize: 65,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 14),
                Text(username,
                    style: const TextStyle(
                        fontSize: 25, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(handle,
                    style: const TextStyle(color: blue)),
                const SizedBox(height: 10),
                Text(bio, textAlign: TextAlign.center),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Редактировать профиль'),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    const ProfileStat(value: '0', label: 'Друзья'),
                    ProfileStat(
                      value: '${collection.length}',
                      label: 'Подарки',
                    ),
                    ProfileStat(
                      value: '${collection.where((g) => g.nft).length}',
                      label: 'NFT',
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                const Divider(color: Colors.white24),
                const Row(
                  children: [
                    Icon(Icons.card_giftcard, color: purple),
                    SizedBox(width: 8),
                    Text('Моя коллекция',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
        if (collection.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text(
                  'Пока нет подарков.\nЗагляните в Starsgramm!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final gift = collection[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: gift.color.withOpacity(0.6),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(gift.emoji,
                            style: const TextStyle(fontSize: 45)),
                        const SizedBox(height: 8),
                        Text(gift.name,
                            textAlign: TextAlign.center),
                        Text(
                          gift.nft ? 'NFT • Демо' : gift.rarity,
                          style: TextStyle(
                            color: gift.color,
                            fontSize: 12,
                          ),
                        ),
                        Text('#${index + 1}',
                            style: const TextStyle(
                                color: Colors.white54)),
                      ],
                    ),
                  );
                },
                childCount: collection.length,
              ),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ],
    );
  }
}

class ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const ProfileStat({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.white54)),
      ],
    );
  }
}

class SettingsPage extends StatelessWidget {
  final int stars;
  final VoidCallback onAddStars;

  const SettingsPage({
    super.key,
    required this.stars,
    required this.onAddStars,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Header(title: 'Настройки'),
        const SizedBox(height: 15),
        ListTile(
          leading: const Icon(Icons.person, color: purple),
          title: const Text('Аккаунт'),
          subtitle: const Text('Настройки профиля'),
          trailing: const Icon(Icons.chevron_right),
        ),
        const ListTile(
          leading: Icon(Icons.lock, color: purple),
          title: Text('Конфиденциальность'),
          trailing: Icon(Icons.chevron_right),
        ),
        const ListTile(
          leading: Icon(Icons.notifications, color: purple),
          title: Text('Уведомления'),
          trailing: Icon(Icons.chevron_right),
        ),
        const ListTile(
          leading: Icon(Icons.palette, color: purple),
          title: Text('Оформление'),
          trailing: Icon(Icons.chevron_right),
        ),
        const Divider(color: Colors.white24),
        ListTile(
          leading: const Icon(Icons.stars, color: Colors.amber),
          title: const Text('Starsgramm Stars'),
          subtitle: Text('Баланс: $stars'),
          trailing: FilledButton(
            onPressed: onAddStars,
            child: const Text('+500'),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(18),
          child: Text(
            'Тестовое пополнение. Реальные платежи пока не подключены.',
            style: TextStyle(color: Colors.white54),
          ),
        ),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'ZexoGramm • версия 1.0',
            style: TextStyle(color: Colors.white38),
          ),
        ),
      ],
    );
  }
}

class Header extends StatelessWidget {
  final String title;

  const Header({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF171D43), bg],
        ),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
