import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/chat_session.dart';
import '../models/message.dart';

const uuid = Uuid();

class ChatProvider extends ChangeNotifier {
  List<ChatSession> _sessions = [];
  ChatSession? _currentSession;
  static const String _sessionsKey = 'chat_sessions';

  WebSocketChannel? _channel;

  ChatProvider() {
    _loadSessions();
    _initWebSocket();
  }

  List<ChatSession> get sessions => _sessions;

  ChatSession? get currentSession => _currentSession;

  Future<void> _loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? sessionsJson = prefs.getString(_sessionsKey);
    if (sessionsJson != null) {
      final List<dynamic> decodedSessions = jsonDecode(sessionsJson);
      _sessions = decodedSessions
          .map((json) => ChatSession.fromJson(json as Map<String, dynamic>))
          .toList();
      if (_sessions.isNotEmpty) {
        _currentSession = _sessions.first;
      }
    }
    if (_sessions.isEmpty) {
      startNewChat();
    }
    notifyListeners();
  }

  Future<void> _saveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> encodedSessions =
        _sessions.map((session) => session.toJson()).toList();
    prefs.setString(_sessionsKey, jsonEncode(encodedSessions));
  }

  void startNewChat() {
    final newSession = ChatSession(
      title: 'New Chat ${sessions.length + 1}',
    );
    newSession.messages.add(
      Message(
        content:
            'Hello! I am a AI assistant. How can I help you today?',
        type: MessageType.assistant,
      ),
    );
    _sessions.insert(0, newSession);
    _currentSession = newSession;
    _saveSessions();
    notifyListeners();
  }

  void switchChatSession(String sessionId) {
    _currentSession = _sessions.firstWhere((s) => s.id == sessionId);
    notifyListeners();
  }

  void deleteChatSession(String sessionId) {
    final sessionIndex = _sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) {
      return; // Session not found
    }

    // Remove the session from the list
    _sessions.removeAt(sessionIndex);

    if (_currentSession?.id == sessionId) {
      if (_sessions.isNotEmpty) {
        _currentSession = _sessions.first;
      } else {
        // If there are no sessions left, start a new one.
        _currentSession = null;
        startNewChat();
      }
    }

    _saveSessions();
    notifyListeners();
  }

  void _initWebSocket() {
    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('ws://echo.websocket.org'),
      );
      _channel!.stream.listen((message) {
        _handleServerMessage(message);
      }, onError: (error) {
        debugPrint('WebSocket Error: $error');
      }, onDone: () {
        debugPrint('WebSocket connection closed.');
      });
    } catch (e) {
      debugPrint('Could not connect to WebSocket: $e');
    }
  }

  void _handleServerMessage(String content) {
    if (_currentSession == null) return;
    if (_currentSession!.messages.isEmpty ||
        _currentSession!.messages.last.type != MessageType.assistant) {
      _currentSession!.messages
          .add(Message(content: content, type: MessageType.assistant));
    } else {
      final lastMessage = _currentSession!.messages.last;
      _currentSession!.messages[_currentSession!.messages.length - 1] =
          lastMessage.copyWith(content: lastMessage.content + content);
    }
    _saveSessions();
    notifyListeners();
  }

  void sendMessage(String content, {String? filePath}) {
    if (_currentSession == null) return;

    if (_currentSession!.title.contains('New Chat')) {
      _currentSession!.title =
          content.substring(0, content.length > 20 ? 20 : content.length);
    }

    _currentSession!.messages
        .add(Message(content: content, type: MessageType.user));
    if (filePath != null) {
      _currentSession!.messages.add(
          Message(content: 'Attached file: $filePath', type: MessageType.user));
    }
    _saveSessions();
    notifyListeners();

    _simulateStreamingResponse(content);
  }

  void _simulateStreamingResponse(String userMessage) async {
    final response =
        'Echoing your message: "$userMessage". Here is some markdown to show formatting: \n\n'
        '# A Heading \n'
        'This is **bold** and *italic* text. \n'
        '`This is a code block.` \n'
        '> This is a blockquote. \n'
        '- List item 1 \n'
        '- List item 2 \n\n';

    _currentSession!.messages.add(
        Message(content: '', type: MessageType.assistant, isStreaming: true));
    notifyListeners();

    final words = response.split(' ');
    for (var word in words) {
      await Future.delayed(const Duration(milliseconds: 50));
      final lastMessage = _currentSession!.messages.last;
      _currentSession!.messages[_currentSession!.messages.length - 1] =
          lastMessage.copyWith(
        content: '${lastMessage.content}$word ',
      );
      notifyListeners();
    }

    final lastMessage = _currentSession!.messages.last;
    _currentSession!.messages[_currentSession!.messages.length - 1] =
        lastMessage.copyWith(isStreaming: false);
    _saveSessions();
    notifyListeners();
  }

  @override
  void dispose() {
    _channel?.sink.close();
    super.dispose();
  }
}
