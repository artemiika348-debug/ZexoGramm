
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const ZexoGrammApp());
}

const blue = Color(0xFF536DFF);
const purple = Color(0xFF9B5CFF);
const dark = Color(0xFF101329);

class Chat {
  Chat({required this.name, this.messages = const []});
  String name;
  List<String> messages;
}

class ZexoGrammApp extends StatelessWidget {
  const ZexoGrammApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZexoGramm',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ),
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
  final List<Chat> chats = [];
  final search = TextEditingController();

  void createChat() {
    final name = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF202440),
        title: const Text('Новый чат'),
        content: TextField(
          controller: name,
          autofocus: true,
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
              if (name.text.trim().isNotEmpty) {
                setState(() {
                  chats.add(Chat(name: name.text.trim()));
                });
                Navigator.pop(context);
                openChat(chats.last);
              }
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );
  }

  void openChat(Chat chat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatPage(
          chat: chat,
          onChanged: () => setState(() {}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = chats.where((chat) =>
      chat.name.toLowerCase().contains(search.text.toLowerCase())
    ).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: dark,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [blue, purple],
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Center(
                child: Text(
                  'Z',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'ZexoGramm',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF171D3C),
              dark,
              Color(0xFF211637),
            ],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Поиск чатов',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.forum_outlined,
                            size: 65,
                            color: Colors.white38,
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'Пока нет чатов',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Создай свой первый чат',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.55),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final chat = filtered[index];
                        return ListTile(
                          onTap: () => openChat(chat),
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundColor: blue,
                            child: Text(
                              chat.name[0].toUpperCase(),
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          title: Text(
                            chat.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            chat.messages.isEmpty
                                ? 'Начни общение'
                                : chat.messages.last,
                            maxLines: 1,
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.white38,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: createChat,
        backgroundColor: blue,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    required this.chat,
    required this.onChanged,
  });

  final Chat chat;
  final VoidCallback onChanged;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();

  void send() {
    final message = controller.text.trim();
    if (message.isEmpty) return;

    setState(() {
      widget.chat.messages.add(message);
    });
    widget.onChanged();
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chat.name),
        backgroundColor: dark,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF171D3C), dark],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: widget.chat.messages.isEmpty
                  ? const Center(
                      child: Text(
                        'Здесь начнётся ваше общение',
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: widget.chat.messages.length,
                      itemBuilder: (context, index) {
                        return Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(13),
                            constraints: const BoxConstraints(
                              maxWidth: 280,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [blue, purple],
                              ),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(widget.chat.messages[index]),
                          ),
                        );
                      },
                    ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        onSubmitted: (_) => send(),
                        decoration: InputDecoration(
                          hintText: 'Сообщение...',
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.08),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: send,
                      icon: const Icon(Icons.send),
                      style: IconButton.styleFrom(
                        backgroundColor: blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        backgroundColor: dark,
      ),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.person_outline),
            title: Text('Профиль'),
            subtitle: Text('Настройки профиля'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.palette_outlined),
            title: Text('Оформление'),
            subtitle: Text('Тёмная тема ZexoGramm'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Уведомления'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('О приложении'),
            subtitle: Text('ZexoGramm 1.0.0'),
          ),
        ],
      ),
    );
  }
}
