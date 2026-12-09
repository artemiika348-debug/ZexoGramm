import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://nbkblayrdfkipdvgtqzi.supabase.co',
    // Replace this placeholder with your Supabase Publishable key.
    publishableKey: 'sb_publishable_4Y0FR4bnWGpnQBGAnkoxiQ_CRHQaZDD',
  );
  runApp(const ZexoGrammApp());
}

const Color bg = Color(0xFF0B1024);
const Color panel = Color(0xFF171F3D);
const Color purple = Color(0xFF815BFF);
const Color blue = Color(0xFF397BFF);
const Color muted = Color(0xFF9AA6C8);
const Color gold = Color(0xFFFFC857);

final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier(ThemeMode.dark);
final ValueNotifier<Color> appAccentColor = ValueNotifier(const Color(0xFF815BFF));

class ZexoGrammApp extends StatelessWidget {
  const ZexoGrammApp({super.key});

  ThemeData buildTheme(Brightness brightness, Color accent) {
    final dark = brightness == Brightness.dark;
    final surface = dark ? const Color(0xFF171F3D) : const Color(0xFFFFFFFF);
    final background = dark ? const Color(0xFF0B1024) : const Color(0xFFF2F4FC);
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
        surface: surface,
      ),
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: dark ? Colors.white : const Color(0xFF15182A),
        elevation: 0,
      ),
      cardColor: surface,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([appThemeMode, appAccentColor]),
    builder: (context, _) => MaterialApp(
      title: 'ZexoGramm',
      debugShowCheckedModeBanner: false,
      themeMode: appThemeMode.value,
      theme: buildTheme(Brightness.light, appAccentColor.value),
      darkTheme: buildTheme(Brightness.dark, appAccentColor.value),
      home: const AuthGate(),
    ),
  );
}

class Gift {
  final String name;
  final String emoji;
  final int price;
  final String rarity;
  final Color color;

  const Gift(this.name, this.emoji, this.price, this.rarity, this.color);
}

final List<Gift> gifts = List.generate(1000, (i) {
  const themes = <String>[
    'Plush', 'Cosmic', 'Royal', 'Crystal', 'Neon',
    'Ocean', 'Magic', 'Golden', 'Dream', 'Pixel'
  ];
  const objects = <String>[
    'Frog', 'Star', 'Heart', 'Crown', 'Rocket', 'Moon',
    'Duck', 'Cat', 'Gem', 'Cloud', 'Rose', 'Dragon',
    'Planet', 'Rabbit', 'Trophy', 'Comet', 'Butterfly',
    'Mushroom', 'Panda', 'Fox', 'Diamond', 'Lantern',
    'Whale', 'Cherry', 'Unicorn', 'Phoenix', 'Treasure',
    'Snowflake', 'Cookie', 'Clover'
  ];
  const emojis = <String>[
    '🐸','⭐','💖','👑','🚀','🌙','🦆','🐱','💎','☁️',
    '🌹','🐉','🪐','🐰','🏆','☄️','🦋','🍄','🐼','🦊',
    '💠','🏮','🐳','🍒','🦄','🔥','🎁','❄️','🍪','🍀'
  ];
  const colors = <Color>[
    Color(0xFF56C7B5), Color(0xFF8A6BFF), Color(0xFFFF6FAE),
    Color(0xFFFFC857), Color(0xFF4F9BFF)
  ];
  final theme = themes[i ~/ 100];
  final objectIndex = i % objects.length;
  final rarityIndex = i % 5;
  final rarity = ['Обычный', 'Необычный', 'Редкий', 'Эпический', 'Легендарный'][rarityIndex];
  return Gift(
    '$theme ${objects[objectIndex]} #${(i + 1).toString().padLeft(3, '0')}',
    emojis[objectIndex],
    i >= 999 ? 10000000 :
    i >= 998 ? 5000000 :
    i >= 997 ? 2000000 :
    i >= 996 ? 1200000 :
    i >= 990 ? 500000 :
    25 + rarityIndex * 75 + (i % 7) * 5,
    rarity,
    colors[rarityIndex],
  );
});

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session == null) return const AuthPage();
        final user = session.user;
        final metadata = user.userMetadata ?? <String, dynamic>{};
        final emailName = (user.email ?? 'zexo_user').split('@').first;
        final name = (metadata['full_name'] as String?)?.trim();
        final username = (metadata['username'] as String?)?.trim();
        return MainPage(
          name: (name == null || name.isEmpty) ? emailName : name,
          username: (username == null || username.isEmpty) ? emailName : username,
        );
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  bool isLogin = false;
  bool busy = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    usernameController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final name = nameController.text.trim();
    final username = usernameController.text.trim().replaceAll('@', '');

    if (email.isEmpty || !email.contains('@')) {
      showMessage('Введи корректную электронную почту.');
      return;
    }
    if (password.length < 6) {
      showMessage('Пароль должен содержать минимум 6 символов.');
      return;
    }
    if (!isLogin && (name.isEmpty || username.isEmpty)) {
      showMessage('Заполни имя и имя пользователя.');
      return;
    }

    setState(() => busy = true);
    try {
      final auth = Supabase.instance.client.auth;
      if (isLogin) {
        await auth.signInWithPassword(email: email, password: password);
      } else {
        final response = await auth.signUp(
          email: email,
          password: password,
          data: {'full_name': name, 'username': username},
        );
        if (response.session == null) {
          showMessage('Проверь почту и подтверди регистрацию, затем войди.');
        }
      }
    } on AuthException catch (error) {
      showMessage(error.message);
    } catch (error) {
      showMessage('Не удалось выполнить запрос. Проверь интернет и настройки Supabase.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: LogoMark(size: 86)),
                  const SizedBox(height: 18),
                  const Text('ZexoGramm', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(isLogin ? 'С возвращением!' : 'Создай свой аккаунт',
                    textAlign: TextAlign.center, style: const TextStyle(color: muted)),
                  const SizedBox(height: 30),
                  if (!isLogin) ...[
                    TextField(controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Твоё имя', prefixIcon: Icon(Icons.person_outline))),
                    const SizedBox(height: 13),
                    TextField(controller: usernameController,
                      decoration: const InputDecoration(labelText: 'Имя пользователя', prefixIcon: Icon(Icons.alternate_email))),
                    const SizedBox(height: 13),
                  ],
                  TextField(controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'Электронная почта', prefixIcon: Icon(Icons.email_outlined))),
                  const SizedBox(height: 13),
                  TextField(controller: passwordController,
                    obscureText: obscurePassword,
                    autofillHints: [isLogin ? AutofillHints.password : AutofillHints.newPassword],
                    decoration: InputDecoration(labelText: 'Пароль', prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => obscurePassword = !obscurePassword))),
                    onSubmitted: (_) => busy ? null : submit()),
                  const SizedBox(height: 22),
                  SizedBox(width: double.infinity, child: FilledButton(
                    onPressed: busy ? null : submit,
                    style: FilledButton.styleFrom(backgroundColor: purple, padding: const EdgeInsets.all(16)),
                    child: busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(isLogin ? 'Войти' : 'Зарегистрироваться'),
                  )),
                  const SizedBox(height: 12),
                  TextButton(onPressed: busy ? null : () => setState(() => isLogin = !isLogin),
                    child: Text(isLogin ? 'Нет аккаунта? Зарегистрироваться' : 'Уже есть аккаунт? Войти')),
                  const SizedBox(height: 8),
                  const Text('Аккаунт сохраняется на сервере. При следующем запуске вход восстановится автоматически.',
                    textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainPage extends StatefulWidget {
  final String name;
  final String username;

  const MainPage({super.key, required this.name, required this.username});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 0;
  int stars = 2500;
  final List<Gift> collection = [];

  void buyGift(Gift gift) {
    if (stars < gift.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Недостаточно тестовых Stars')),
      );
      return;
    }
    setState(() {
      stars -= gift.price;
      collection.add(gift);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Подарок «${gift.name}» добавлен в коллекцию')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ChatsPage(name: widget.name),
      StarsgrammPage(stars: stars, onBuy: buyGift),
      ProfilePage(
        name: widget.name,
        username: widget.username,
        collection: collection,
      ),
      SettingsPage(
        stars: stars,
        onAddStars: () => setState(() => stars += 500),
        onThemeChanged: (mode) => appThemeMode.value = mode,
        onAccentChanged: (color) => appAccentColor.value = color,
        onLogout: () async {
          try {
            await Supabase.instance.client.auth.signOut();
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Не удалось выйти. Проверь интернет.')),
              );
            }
          }
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Чаты'),
          NavigationDestination(icon: Icon(Icons.card_giftcard), label: 'Starsgramm'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профиль'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Настройки'),
        ],
      ),
    );
  }
}

class ChatsPage extends StatelessWidget {
  final String name;
  const ChatsPage({super.key, required this.name});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const Header(title: 'Сообщения'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Поиск',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                ChatTile(
                  title: 'ZexoGramm',
                  message: 'Добро пожаловать, $name!',
                  emoji: 'Z',
                  time: 'сейчас',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DemoChatPage(title: 'ZexoGramm'),
                    ),
                  ),
                ),
                ChatTile(
                  title: 'Избранное',
                  message: 'Личные заметки',
                  emoji: '⭐',
                  time: '',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DemoChatPage(title: 'Избранное'),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Center(
                  child: Text(
                    'Это локальный прототип. Другие пользователи и серверные чаты ещё не подключены.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

class ChatTile extends StatelessWidget {
  final String title;
  final String message;
  final String emoji;
  final String time;
  final VoidCallback onTap;

  const ChatTile({
    super.key,
    required this.title,
    required this.message,
    required this.emoji,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Material(
          color: panel.withOpacity(.78),
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
              child: Row(children: [
                Container(
                  width: 54, height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [purple.withOpacity(.9), blue.withOpacity(.8)]),
                    boxShadow: [BoxShadow(color: purple.withOpacity(.18), blurRadius: 14)],
                  ),
                  alignment: Alignment.center,
                  child: Text(emoji, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 13),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 5),
                    Text(message, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted, fontSize: 12)),
                  ],
                )),
                const SizedBox(width: 8),
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(time, style: const TextStyle(color: muted, fontSize: 10)),
                  const SizedBox(height: 7),
                  const Icon(Icons.chevron_right, color: muted, size: 18),
                ]),
              ]),
            ),
          ),
        ),
      );
}

class DemoChatPage extends StatefulWidget {
  final String title;
  const DemoChatPage({super.key, required this.title});

  @override
  State<DemoChatPage> createState() => _DemoChatPageState();
}

class _DemoChatPageState extends State<DemoChatPage> {
  final controller = TextEditingController();
  final messages = <String>['Добро пожаловать в ZexoGramm!'];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title), backgroundColor: panel),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) => Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: purple.withOpacity(.28),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(messages[i]),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        decoration: const InputDecoration(
                          hintText: 'Сообщение',
                          filled: true,
                          fillColor: panel,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        final value = controller.text.trim();
                        if (value.isEmpty) return;
                        setState(() {
                          messages.add(value);
                          controller.clear();
                        });
                      },
                      icon: const Icon(Icons.send, color: purple),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class StarsgrammPage extends StatefulWidget {
  final int stars;
  final ValueChanged<Gift> onBuy;

  const StarsgrammPage({super.key, required this.stars, required this.onBuy});

  @override
  State<StarsgrammPage> createState() => _StarsgrammPageState();
}

class _StarsgrammPageState extends State<StarsgrammPage> {
  String search = '';
  String filter = 'Все';

  @override
  Widget build(BuildContext context) {
    final filtered = gifts.where((gift) {
      final matchesSearch = gift.name.toLowerCase().contains(search.toLowerCase());
      final matchesFilter = filter == 'Все' || gift.rarity == filter;
      return matchesSearch && matchesFilter;
    }).toList();

    return Column(
      children: [
        Header(title: 'Подарки', trailing: '⭐ ${widget.stars}'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: TextField(
            onChanged: (value) => setState(() => search = value),
            decoration: InputDecoration(
              hintText: 'Найти подарок',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: ['Все', 'Обычный', 'Необычный', 'Редкий', 'Эпический', 'Легендарный']
                .map((item) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(item),
                        selected: filter == item,
                        onSelected: (_) => setState(() => filter = item),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filtered.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: .82,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (_, i) => GiftCard(
              gift: filtered[i],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GiftDetails(
                    gift: filtered[i],
                    onBuy: () {
                      widget.onBuy(filtered[i]);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class GiftCard extends StatelessWidget {
  final Gift gift;
  final VoidCallback onTap;

  const GiftCard({super.key, required this.gift, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [gift.color.withOpacity(.20), panel, const Color(0xFF111832)],
            ),
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: gift.color.withOpacity(.42)),
            boxShadow: [BoxShadow(color: gift.color.withOpacity(.10), blurRadius: 16, offset: const Offset(0, 7))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Text(gift.emoji, style: const TextStyle(fontSize: 58)),
                ),
              ),
              Text(gift.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(gift.rarity,
                  style: TextStyle(color: gift.color, fontSize: 11)),
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(Icons.star, color: gold, size: 17),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('${gift.price}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 13, color: gift.color),
                ],
              ),
            ],
          ),
        ),
      );
}

class GiftDetails extends StatelessWidget {
  final Gift gift;
  final VoidCallback onBuy;

  const GiftDetails({super.key, required this.gift, required this.onBuy});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Подарок'), backgroundColor: panel),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(gift.emoji, style: const TextStyle(fontSize: 110)),
                const SizedBox(height: 20),
                Text(gift.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(gift.rarity, style: TextStyle(color: gift.color)),
                const SizedBox(height: 18),
                Text('⭐ ${gift.price}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onBuy,
                    style: FilledButton.styleFrom(backgroundColor: purple),
                    child: const Text('Получить подарок'),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Покупка демонстрационная: Stars не имеют денежной стоимости, а NFT не выпускаются в блокчейне.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      );
}

class ProfilePage extends StatelessWidget {
  final String name;
  final String username;
  final List<Gift> collection;

  const ProfilePage({
    super.key,
    required this.name,
    required this.username,
    required this.collection,
  });

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const Header(title: 'Профиль'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Center(child: LogoMark(size: 100)),
                const SizedBox(height: 14),
                Text(name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                Text('@$username',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: muted)),
                const SizedBox(height: 25),
                Text(
                  'Коллекция • ${collection.length}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (collection.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Пока нет подарков. Загляни в Starsgramm!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: collection.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: .9,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemBuilder: (_, i) => Container(
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(collection[i].emoji,
                              style: const TextStyle(fontSize: 34)),
                          Padding(
                            padding: const EdgeInsets.all(4),
                            child: Text(
                              collection[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
}

class SettingsPage extends StatelessWidget {
  final int stars;
  final VoidCallback onAddStars;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<Color> onAccentChanged;
  final VoidCallback onLogout;

  const SettingsPage({
    super.key,
    required this.stars,
    required this.onAddStars,
    required this.onThemeChanged,
    required this.onAccentChanged,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const Header(title: 'Настройки'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: panel,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Баланс Starsgramm',
                          style: TextStyle(color: muted)),
                      const SizedBox(height: 8),
                      Text('⭐ $stars',
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: onAddStars,
                          icon: const Icon(Icons.add),
                          label: const Text('+500 тестовых Stars'),
                          style: FilledButton.styleFrom(backgroundColor: purple),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Внешний вид', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: appThemeMode,
                  builder: (context, mode, _) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Тема приложения', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, children: [
                          ChoiceChip(label: const Text('Системная'), selected: mode == ThemeMode.system, onSelected: (_) => onThemeChanged(ThemeMode.system)),
                          ChoiceChip(label: const Text('Светлая'), selected: mode == ThemeMode.light, onSelected: (_) => onThemeChanged(ThemeMode.light)),
                          ChoiceChip(label: const Text('Тёмная'), selected: mode == ThemeMode.dark, onSelected: (_) => onThemeChanged(ThemeMode.dark)),
                        ]),
                        const SizedBox(height: 14),
                        const Text('Цвет оформления', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        ValueListenableBuilder<Color>(
                          valueListenable: appAccentColor,
                          builder: (context, selected, _) => Wrap(spacing: 12, children: const [
                            Color(0xFF815BFF), Color(0xFF397BFF), Color(0xFFFF4F9A),
                            Color(0xFF00A88F), Color(0xFFFF9F43), Color(0xFF8A9AAE),
                          ].map((color) => GestureDetector(
                            onTap: () => onAccentChanged(color),
                            child: Container(
                              width: 34, height: 34,
                              decoration: BoxDecoration(color: color, shape: BoxShape.circle,
                                border: Border.all(color: selected == color ? Colors.white : Colors.transparent, width: 3)),
                            ),
                          )).toList()),
                        ),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const ListTile(
                  leading: Icon(Icons.workspace_premium, color: gold),
                  title: Text('ZexoGramm Premium'),
                  subtitle: Text('Скоро появится'),
                ),
                const Divider(color: muted),
                const ListTile(
                  leading: Icon(Icons.lock_outline),
                  title: Text('Конфиденциальность'),
                  subtitle: Text('Демонстрационный режим'),
                ),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('О приложении'),
                  subtitle: Text('ZexoGramm • тестовая версия'),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Выйти из аккаунта'),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Авторизация и профиль подключены к Supabase. Баланс и подарки пока демонстрационные.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      );
}

class Header extends StatelessWidget {
  final String title;
  final String? trailing;

  const Header({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 15),
        child: Row(
          children: [
            const LogoMark(size: 38),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(color: gold, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      );
}

class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .32),
          gradient: const LinearGradient(colors: [purple, blue]),
          boxShadow: [
            BoxShadow(
              color: purple.withOpacity(.22),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Text(
          'Z',
          style: TextStyle(
            fontSize: size * .62,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      );
}
