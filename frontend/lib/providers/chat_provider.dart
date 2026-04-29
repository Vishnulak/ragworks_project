import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';

class ChatMessage {
  final String id;
  final String message;
  final bool isUser;
  final DateTime timestamp;
  final List<String>? sources;

  ChatMessage({
    required this.id,
    required this.message,
    required this.isUser,
    required this.timestamp,
    this.sources,
  });
}

class ChatProvider extends ChangeNotifier {
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> sendMessage({
    required String projectId,
    required String message,
  }) async {
    // Add user message immediately
    _messages.add(ChatMessage(
      id: DateTime.now().toString(),
      message: message,
      isUser: true,
      timestamp: DateTime.now(),
    ));
    notifyListeners();

    _isLoading = true;
    _error = null;

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.chatEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'project_id': projectId,
          'question': message,
        }),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          final chatData = data['data'];
          _messages.add(ChatMessage(
            id: DateTime.now().toString(),
            message: chatData['answer'] ?? 'No response',
            isUser: false,
            timestamp: DateTime.now(),
            sources: List<String>.from(chatData['sources'] ?? []),
          ));
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to get response';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _messages = [];
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
