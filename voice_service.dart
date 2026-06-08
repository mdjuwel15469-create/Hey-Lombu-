import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isAvailable = false;
  String _recognizedText = '';
  double _soundLevel = 0.0;
  String _selectedLocale = 'en-US';

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isAvailable => _isAvailable;
  String get recognizedText => _recognizedText;
  double get soundLevel => _soundLevel;

  final List<Map<String, String>> supportedLocales = [
    {'name': 'English', 'locale': 'en-US'},
    {'name': 'Hindi', 'locale': 'hi-IN'},
    {'name': 'Bangla', 'locale': 'bn-BD'},
  ];

  Future<void> initialize() async {
    _isAvailable = await _speech.initialize(
      onStatus: _onStatus,
      onError: _onError,
    );

    // TTS settings
    await _tts.setLanguage('en-US');
    await _tts.setPitch(0.9);
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);

    _tts.setStartHandler(() {
      _isSpeaking = true;
      notifyListeners();
    });
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });
    _tts.setErrorHandler((msg) {
      _isSpeaking = false;
      notifyListeners();
    });

    notifyListeners();
  }

  void _onStatus(String status) {
    _isListening = status == 'listening';
    notifyListeners();
  }

  void _onError(dynamic error) {
    _isListening = false;
    notifyListeners();
  }

  Future<void> startListening({
    required Function(String text) onResult,
    String? locale,
  }) async {
    if (!_isAvailable || _isListening) return;

    // Stop TTS if speaking
    if (_isSpeaking) await stopSpeaking();

    _recognizedText = '';
    _isListening = true;
    notifyListeners();

    await _speech.listen(
      onResult: (result) {
        _recognizedText = result.recognizedWords;
        _soundLevel = result.hasConfidenceRating ? result.confidence : 0.8;
        notifyListeners();

        if (result.finalResult && _recognizedText.isNotEmpty) {
          onResult(_recognizedText);
        }
      },
      localeId: locale ?? _selectedLocale,
      listenMode: stt.ListenMode.confirmation,
      cancelOnError: true,
      onSoundLevelChange: (level) {
        _soundLevel = level;
        notifyListeners();
      },
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
    _isListening = false;
    notifyListeners();
  }

  Future<void> speak(String text, {String? locale}) async {
    if (_isListening) await stopListening();

    // Set language based on locale
    final lang = locale ?? _detectLanguage(text);
    await _tts.setLanguage(lang);

    // Remove markdown-like characters for cleaner speech
    final cleanText = text
        .replaceAll('*', '')
        .replaceAll('#', '')
        .replaceAll('`', '')
        .replaceAll('_', ' ');

    await _tts.speak(cleanText);
  }

  String _detectLanguage(String text) {
    // Simple heuristic: check for Hindi/Devanagari chars
    if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) return 'hi-IN';
    if (RegExp(r'[\u0980-\u09FF]').hasMatch(text)) return 'bn-BD';
    return 'en-US';
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    _isSpeaking = false;
    notifyListeners();
  }

  void setLocale(String locale) {
    _selectedLocale = locale;
    notifyListeners();
  }

  Future<void> dispose() async {
    await _speech.stop();
    await _tts.stop();
    super.dispose();
  }
}
