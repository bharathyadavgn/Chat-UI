import 'package:uuid/uuid.dart';
import 'message.dart';

const uuid = Uuid();

class ChatSession {
  final String id;
  String title;
  final List<Message> messages;

  ChatSession({
    String? id,
    String? title,
    List<Message>? messages,
  }) : id = id ?? uuid.v4(),
        title = title ?? 'New Chat',
        messages = messages ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'messages': messages.map((m) => m.toJson()).toList(),
    };
  }

  static ChatSession fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'],
      title: json['title'],
      messages: (json['messages'] as List)
          .map((m) => Message.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}