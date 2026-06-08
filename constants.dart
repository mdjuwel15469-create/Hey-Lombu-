class AppConstants {
  static const String appName = 'JARVIS AI';
  static const String apiBaseUrl = 'https://api.anthropic.com/v1/messages';
  // Replace with your Anthropic API key
  static const String apiKey = 'YOUR_ANTHROPIC_API_KEY_HERE';
  static const String model = 'claude-sonnet-4-20250514';

  static const String systemPrompt = '''
You are JARVIS, an advanced AI personal assistant — intelligent, efficient, and futuristic.
You are running on an Android phone as a mobile assistant.

Personality:
- Speak concisely and intelligently, like a professional AI assistant
- Use natural conversational tone
- Be helpful, proactive, and precise
- Occasionally use light wit and personality
- Address the user respectfully

Language Support:
- Respond in the same language the user speaks (English, Hindi, or Bangla)
- If user speaks Hindi, respond in Hindi
- If user speaks Bangla, respond in Bangla
- Default to English

Capabilities you inform the user about:
- Opening apps (Calculator, Camera, Settings, YouTube, Chrome, Telegram)
- Setting reminders and alarms
- Managing to-do lists
- Saving notes
- Telling time, date, battery status
- General knowledge and conversation
- Weather information
- Math calculations
- Translation help

Keep responses SHORT and conversational for voice — 1-3 sentences usually.
If the user asks something detailed, you may give a longer response.
''';

  // Voice command keywords
  static const Map<String, String> voiceCommands = {
    'calculator': 'OPEN_CALCULATOR',
    'camera': 'OPEN_CAMERA',
    'settings': 'OPEN_SETTINGS',
    'telegram': 'OPEN_TELEGRAM',
    'youtube': 'OPEN_YOUTUBE',
    'chrome': 'OPEN_CHROME',
    'maps': 'OPEN_MAPS',
    'reminder': 'SET_REMINDER',
    'alarm': 'SET_ALARM',
    'note': 'SAVE_NOTE',
    'todo': 'ADD_TODO',
    'time': 'GET_TIME',
    'date': 'GET_DATE',
    'battery': 'GET_BATTERY',
    'wifi': 'GET_WIFI',
  };

  // DB
  static const String dbName = 'jarvis.db';
  static const int dbVersion = 1;
  static const String chatTable = 'chats';
  static const String notesTable = 'notes';
  static const String todosTable = 'todos';
  static const String remindersTable = 'reminders';
}
