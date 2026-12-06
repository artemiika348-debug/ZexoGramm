
import 'package:flutter/material.dart';

void main() => runApp(const ZexoGrammApp());

const purple = Color(0xFF7867FF);
const navy = Color(0xFF101A35);

class Chat {
  final String name;
  final List<Message> messages = [];

  Chat(this.name);
}

class Message {
  final String text;
  final DateTime time;

  Message(this.text) : time = DateTime.now();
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
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ChatsScreen(),
    );
  }
}

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final List<Chat> chats = [];
  String search = '';

  Future<void> createChat() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новый чат'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Имя собеседника',
            prefixIcon: Icon(Icons.person),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (name != null && name.trim().isNotEmpty) {
      final chat = Chat(name.trim());

      setState(() {
        chats.insert(0, chat);
      });

      openChat(chat);
    }
  }

  void openChat(Chat chat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConversationScreen(
          chat: chat,
          onMessageSent: () {
            setState(() {
              chats.remove(chat);
              chats.insert(0, chat);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = chats.where((chat) =>
      chat.name.toLowerCase().contains(search.toLowerCase())
    ).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: const Text(
          'ZexoGramm',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Поиск чатов'),
                  content: TextField(
                    autofocus: true,
                    onChanged: (value) {
                      setState(() => search = value);
                    },
                    decoration: const InputDecoration(
                      hintText: 'Имя собеседника',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        setState(() => search = '');
                        Navigator.pop(context);
                      },
                      child: const Text('Закрыть'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: filtered.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.forum_outlined,
                    size: 85,
                    color: purple,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Пока нет чатов',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Создай свой первый чат!',
                    style: TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 25),
                  FilledButton.icon(
                    onPressed: createChat,
                    icon: const Icon(Icons.add),
                    label: const Text('Новый чат'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final chat = filtered[index];
                final last = chat.messages.isEmpty
                    ? 'Начни переписку'
                    : chat.messages.last.text;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: purple,
                    child: Text(
                      chat.name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 21),
                    ),
                  ),
                  title: Text(
                    chat.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    last,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => openChat(chat),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: purple,
        onPressed: createChat,
        child: const Icon(Icons.edit),
      ),
    );
  }
}

class ConversationScreen extends StatefulWidget {
  final Chat chat;
  final VoidCallback onMessageSent;

  const ConversationScreen({
    super.key,
    required this.chat,
    required this.onMessageSent,
  });

  @override
  State<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  void sendMessage() {
    final text = controller.text.trim();

    if (text.isEmpty) return;

    setState(() {
      widget.chat.messages.add(Message(text));
      controller.clear();
    });

    widget.onMessageSent();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.chat.messages;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: purple,
              child: Text(widget.chat.name[0].toUpperCase()),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(widget.chat.name)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Text(
                      'Напиши первое сообщение 👋',
                      style: TextStyle(color: Colors.white60),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];

                      return Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          constraints: const BoxConstraints(
                            maxWidth: 290,
                          ),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: purple,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.end,
                            children: [
                              Text(
                                message.text,
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${message.time.hour.toString().padLeft(2, '0')}:${message.time.minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Сообщение...',
                        filled: true,
                        fillColor: const Color(0xFF1B294B),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: purple,
                    child: IconButton(
                      onPressed: sendMessage,
                      icon: const Icon(Icons.send),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
