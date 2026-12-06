
import 'package:flutter/material.dart';

void main() {
  runApp(const ZexoGrammApp());
}

const purple = Color(0xFF7867FF);
const navy = Color(0xFF101A35);

class ZexoGrammApp extends StatelessWidget {
  const ZexoGrammApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZexoGramm',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: purple,
                  child: Text('Z', style: TextStyle(
                    fontSize: 64, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 22),
                const Text('ZexoGramm', style: TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('Общайся без границ'),
                const SizedBox(height: 40),
                const TextField(
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Номер телефона',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChatsScreen(),
                        ),
                      );
                    },
                    child: const Text('Продолжить'),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Демо-вход. SMS пока не подключены.',
                  style: TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  int tab = 0;
  String search = '';

  final chats = [
    ['Александр', 'Привет! Как дела?', '15:42', 'A', '2'],
    ['Мария', 'Отправила тебе фото 📷', '14:18', 'М', '1'],
    ['Друзья', 'Денис: Всем привет!', '12:05', 'Д', '5'],
    ['ZexoGramm', 'Добро пожаловать! 🚀', 'Вчера', 'Z', ''],
    ['Иван', 'Увидимся завтра', 'Вчера', 'И', ''],
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = chats.where((chat) =>
      chat[0].toLowerCase().contains(search.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: const Text('ZexoGramm', style: TextStyle(
          fontWeight: FontWeight.bold, fontSize: 24)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ChatSearch(chats),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (value) => setState(() => search = value),
              decoration: InputDecoration(
                hintText: 'Поиск чатов',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF1B294B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _filter('Все', 0),
                const SizedBox(width: 10),
                _filter('Личные', 1),
                const SizedBox(width: 10),
                _filter('Группы', 2),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final chat = filtered[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 7),
                  leading: CircleAvatar(
                    radius: 27,
                    backgroundColor: [
                      purple,
                      Colors.blue,
                      Colors.deepPurple,
                      Colors.indigo,
                      Colors.teal,
                    ][index % 5],
                    child: Text(chat[3], style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(chat[0], style: const TextStyle(
                    fontWeight: FontWeight.bold)),
                  subtitle: Text(chat[1], maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(chat[2], style: const TextStyle(
                        fontSize: 11, color: Colors.white54)),
                      if (chat[4].isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 5),
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: purple, shape: BoxShape.circle),
                          child: Text(chat[4], style: const TextStyle(
                            fontSize: 10)),
                        ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(context,
                      MaterialPageRoute(
                        builder: (_) => ConversationScreen(
                          name: chat[0],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: purple,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Скоро: новый чат')),
          );
        },
        child: const Icon(Icons.edit),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF172342),
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline), label: 'Чаты'),
          NavigationDestination(
            icon: Icon(Icons.contacts_outlined), label: 'Контакты'),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined), label: 'Настройки'),
        ],
      ),
    );
  }

  Widget _filter(String title, int index) {
    return ChoiceChip(
      label: Text(title),
      selected: tab == index,
      onSelected: (_) => setState(() => tab = index),
      selectedColor: purple,
    );
  }
}

class ChatSearch extends SearchDelegate<String> {
  final List<List<String>> chats;
  ChatSearch(this.chats);

  @override
  List<Widget> buildActions(BuildContext context) => [
    IconButton(
      icon: const Icon(Icons.clear),
      onPressed: () => query = '',
    ),
  ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, ''),
  );

  @override
  Widget buildResults(BuildContext context) => _results();

  @override
  Widget buildSuggestions(BuildContext context) => _results();

  Widget _results() {
    final results = chats.where((c) =>
      c[0].toLowerCase().contains(query.toLowerCase())).toList();

    return ListView(
      children: results.map((c) => ListTile(
        leading: CircleAvatar(child: Text(c[3])),
        title: Text(c[0]),
        subtitle: Text(c[1]),
      )).toList(),
    );
  }
}

class ConversationScreen extends StatelessWidget {
  final String name;
  const ConversationScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        backgroundColor: navy,
      ),
      body: const Center(
        child: Text(
          'Это начало новой переписки 💬',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
