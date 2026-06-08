import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../services/app_launcher_service.dart';
import '../services/device_service.dart';
import '../utils/database_helper.dart';

enum ChatState { idle, listening, thinking, speaking }

class ChatProvider extends ChangeNotifier {
  final AIService _aiService = AIService();
  final AppLauncherService _launcherService = AppLauncherService();
  final DeviceService _deviceService = DeviceService();
  final DatabaseHelper _db = DatabaseHelper();

  List<ChatMessage> _messages = [];
  ChatState _state = ChatState.idle;
  bool _isLoading = false;
  String? _errorMsg;

  List<ChatMessage> get messages => _messages;
  ChatState get state => _state;
  bool get isLoading => _isLoading;
  String? get errorMsg => _errorMsg;

  Future<void> loadHistory() async {
    _messages = await _db.getChats();
    notifyListeners();
  }

  Future<String> sendMessage(String text, {bool isVoice = false}) async {
    if (text.trim().isEmpty) return '';

    // Add user message
    final userMsg = ChatMessage(
      role: MessageRole.user,
      content: text.trim(),
      isVoice: isVoice,
    );
    _messages.add(userMsg);
    await _db.insertChat(userMsg);
    _state = ChatState.thinking;
    _isLoading = true;
    _errorMsg = null;
    notifyListeners();

    String response = '';

    try {
      // 1. Check device commands first
      response = await _checkDeviceCommands(text);

      // 2. Check app launch commands
      if (response.isEmpty) {
        response = await _launcherService.handleVoiceCommand(text);
      }

      // 3. Fall back to AI
      if (response.isEmpty) {
        response = await _aiService.sendMessage(
          userMessage: text,
          history: _messages.where((m) => m.role != MessageRole.assistant ||
              _messages.indexOf(m) < _messages.length - 1).toList(),
        );
      }
    } catch (e) {
      response = "Sorry, I encountered an error. Please try again.";
      _errorMsg = e.toString();
    }

    // Add assistant message
    final assistantMsg = ChatMessage(
      role: MessageRole.assistant,
      content: response,
      isVoice: isVoice,
    );
    _messages.add(assistantMsg);
    await _db.insertChat(assistantMsg);

    _state = ChatState.idle;
    _isLoading = false;
    notifyListeners();

    return response;
  }

  Future<String> _checkDeviceCommands(String text) async {
    final lower = text.toLowerCase();

    if (lower.contains('battery') || lower.contains('charge') ||
        lower.contains('battery')) {
      return await _deviceService.getBatteryInfo();
    }
    if ((lower.contains('what') || lower.contains('tell')) &&
        lower.contains('time')) {
      return "The current time is ${_deviceService.getCurrentTime()}.";
    }
    if ((lower.contains('what') || lower.contains('tell')) &&
        lower.contains('date')) {
      return "Today is ${_deviceService.getCurrentDate()}.";
    }
    if (lower.contains('wifi') || lower.contains('internet') ||
        lower.contains('network') || lower.contains('connection')) {
      return await _deviceService.getConnectivityInfo();
    }
    if (lower.contains('device info') || lower.contains('phone info') ||
        lower.contains('system info')) {
      final info = await _deviceService.getDeviceInfo();
      return "You're using a ${info['brand']} ${info['model']} running Android ${info['android']}.";
    }

    return '';
  }

  Future<void> clearHistory() async {
    await _db.clearChats();
    _messages = [];
    notifyListeners();
  }

  void setState(ChatState newState) {
    _state = newState;
    notifyListeners();
  }
}
