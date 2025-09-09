import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/user_input.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ChatProvider>().addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat UI'),
        backgroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: const Text(
                  "Recent Chats",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined, size: 22), // pen icon
                title: const Text(
                  "New chat",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () {
                  Provider.of<ChatProvider>(context, listen: false)
                      .startNewChat();
                  Navigator.of(context).pop();
                },
              ),

              const SizedBox(height: 8),
              const Divider(),

              // Chat Sessions List
              Expanded(
                child: Consumer<ChatProvider>(
                  builder: (context, provider, child) {
                    if (provider.sessions.isEmpty) {
                      return const Center(
                        child: Text(
                          "No recent chats",
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: provider.sessions.length,
                      itemBuilder: (context, index) {
                        final session = provider.sessions[index];
                        final isSelected =
                            provider.currentSession?.id == session.id;

                        return Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.grey[200] : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            title: Text(
                              session.title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle( fontWeight: FontWeight.w500,fontSize: 14),
                            ),
                            onTap: () {
                              provider.switchChatSession(session.id);
                              Navigator.of(context).pop();
                            },
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_forever,
                                  color: Colors.red, size: 18),
                              tooltip: "Delete Chat",
                              onPressed: () {
                                provider.deleteChatSession(session.id);
                              },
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
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Consumer<ChatProvider>(
                builder: (context, provider, child) {
                  if (provider.currentSession == null) {
                    return const Center(
                      child: Text('Start a new chat!'),
                    );
                  }
                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: provider.currentSession!.messages.length,
                    itemBuilder: (context, index) {
                      final message = provider.currentSession!.messages[index];
                      return MessageBubble(message: message);
                    },
                  );
                },
              ),
            ),
            const UserInput(),
          ],
        ),
      ),
    );
  }
}
