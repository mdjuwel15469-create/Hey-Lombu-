import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../utils/constants.dart';

class AIService {
  static const int _maxHistoryMessages = 20;

  Future<String> sendMessage({
    required String userMessage,
    required List<ChatMessage> history,
  }) async {
    try {
      // Build messages array (keep last N messages for context)
      final recentHistory = history.length > _maxHistoryMessages
          ? history.sublist(history.length - _maxHistoryMessages)
          : history;

      final messages = [
        ...recentHistory.map((m) => m.toApiMessage()),
        {'role': 'user', 'content': userMessage},
      ];

      final response = await http
          .post(
            Uri.parse(AppConstants.apiBaseUrl),
            headers: {
              'Content-Type': 'application/json',
              'x-api-key': AppConstants.apiKey,
              'anthropic-version': '2023-06-01',
            },
            body: jsonEncode({
              'model': AppConstants.model,
              'max_tokens': 1024,
              'system': AppConstants.systemPrompt,
              'messages': messages,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['content'][0]['text'] as String;
        return text.trim();
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error']?['message'] ?? 'API error ${response.statusCode}');
      }
    } on Exception catch (e) {
      return _getOfflineResponse(userMessage, e.toString());
    }
  }

  // Offline fallback responses
  String _getOfflineResponse(String message, String error) {
    final lower = message.toLowerCase();

    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return "Hello! I'm JARVIS, your AI assistant. I'm currently in offline mode — please check your internet connection to unlock my full capabilities.";
    }
    if (lower.contains('time')) {
      final now = DateTime.now();
      return "The current time is ${now.hour}:${now.minute.toString().padLeft(2, '0')}.";
    }
    if (lower.contains('date')) {
      final now = DateTime.now();
      return "Today is ${now.day}/${now.month}/${now.year}.";
    }
    if (lower.contains('battery')) {
      return "Please check your status bar for battery information.";
    }
    if (lower.contains('namaste') || lower.contains('namaskar')) {
      return "Namaste! Main JARVIS hoon, aapka AI assistant. Abhi offline mode mein hoon — poori capabilities ke liye internet connect karein.";
    }

    return "I'm currently offline. Please connect to the internet for full AI responses. Basic commands still work!";
  }
}
