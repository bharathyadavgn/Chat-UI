enum MessageType { user, assistant }

class Message {
  final String content;
  final MessageType type;
  final bool isStreaming;

  Message({
    required this.content,
    required this.type,
    this.isStreaming = false,
  });

  Message copyWith({
    String? content,
    MessageType? type,
    bool? isStreaming,
  }) {
    return Message(
      content: content ?? this.content,
      type: type ?? this.type,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'type': type.toString().split('.').last,
      'isStreaming': isStreaming,
    };
  }

  static Message fromJson(Map<String, dynamic> json) {
    return Message(
      content: json['content'],
      type: MessageType.values.firstWhere(
        (e) => e.toString() == 'MessageType.${json['type']}',
      ),
      isStreaming: json['isStreaming'] ?? false,
    );
  }
}
