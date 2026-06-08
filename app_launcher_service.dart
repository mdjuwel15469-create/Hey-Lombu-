import 'package:android_intent_plus/android_intent.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';

class AppLauncherService {
  Future<String> handleVoiceCommand(String text) async {
    final lower = text.toLowerCase();

    if (lower.contains('calculator') || lower.contains('calc') ||
        lower.contains('calculator') || lower.contains('kalkulator')) {
      await _openCalculator();
      return "Opening Calculator for you.";
    }
    if (lower.contains('camera') || lower.contains('photo') ||
        lower.contains('camera')) {
      await _openCamera();
      return "Opening Camera. Say cheese!";
    }
    if (lower.contains('setting') || lower.contains('settings') ||
        lower.contains('setting')) {
      await _openSettings();
      return "Opening Settings.";
    }
    if (lower.contains('telegram')) {
      await _openTelegram();
      return "Opening Telegram for you.";
    }
    if (lower.contains('youtube') || lower.contains('video')) {
      await _openYouTube();
      return "Opening YouTube. Enjoy!";
    }
    if (lower.contains('chrome') || lower.contains('browser') ||
        lower.contains('internet')) {
      await _openChrome();
      return "Opening Chrome browser.";
    }
    if (lower.contains('maps') || lower.contains('location') ||
        lower.contains('navigate')) {
      await _openMaps();
      return "Opening Google Maps.";
    }
    if (lower.contains('whatsapp')) {
      await _openWhatsApp();
      return "Opening WhatsApp.";
    }
    if (lower.contains('gmail') || lower.contains('email')) {
      await _openGmail();
      return "Opening Gmail.";
    }
    if (lower.contains('spotify') || lower.contains('music') ||
        lower.contains('song') || lower.contains('gaana')) {
      await _openSpotify();
      return "Opening Spotify. Let's vibe!";
    }
    if (lower.contains('phone') || lower.contains('call') ||
        lower.contains('dial')) {
      await _openDialer();
      return "Opening Phone dialer.";
    }
    if (lower.contains('contact')) {
      await _openContacts();
      return "Opening Contacts.";
    }

    return ''; // Not a command
  }

  Future<void> _openCalculator() async {
    try {
      const intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: 'android.intent.category.APP_CALCULATOR',
      );
      await intent.launch();
    } catch (_) {
      await launchUrl(Uri.parse('market://search?q=calculator'));
    }
  }

  Future<void> _openCamera() async {
    try {
      const intent = AndroidIntent(
        action: 'android.media.action.STILL_IMAGE_CAMERA',
      );
      await intent.launch();
    } catch (_) {}
  }

  Future<void> _openSettings() async {
    try {
      const intent = AndroidIntent(
        action: 'android.settings.SETTINGS',
      );
      await intent.launch();
    } catch (_) {}
  }

  Future<void> _openTelegram() async {
    final uri = Uri.parse('tg://');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await launchUrl(Uri.parse(
          'https://play.google.com/store/apps/details?id=org.telegram.messenger'));
    }
  }

  Future<void> _openYouTube() async {
    final uri = Uri.parse('youtube://');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await launchUrl(Uri.parse('https://youtube.com'),
          mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openChrome() async {
    try {
      const intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        package: 'com.android.chrome',
      );
      await intent.launch();
    } catch (_) {
      await launchUrl(Uri.parse('https://google.com'),
          mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openMaps() async {
    final uri = Uri.parse('geo:0,0?q=');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse('whatsapp://');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openGmail() async {
    final uri = Uri.parse('googlegmail://');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await launchUrl(Uri.parse('https://mail.google.com'),
          mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openSpotify() async {
    final uri = Uri.parse('spotify:');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openDialer() async {
    await launchUrl(Uri.parse('tel:'));
  }

  Future<void> _openContacts() async {
    const intent = AndroidIntent(
      action: 'android.intent.action.VIEW',
      data: 'content://contacts/people/',
    );
    await intent.launch();
  }
}
