import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/app_launcher_service.dart';

// ─── STATUS CARD ──────────────────────────────────────────────────────────────
class StatusCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const StatusCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: JarvisTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: JarvisTheme.textDim,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── QUICK ACTIONS ────────────────────────────────────────────────────────────
class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final launcher = AppLauncherService();

    final actions = [
      _QuickAction(
        icon: Icons.calculate_outlined,
        label: 'Calculator',
        color: const Color(0xFF06D6A0),
        onTap: () => launcher.handleVoiceCommand('calculator'),
      ),
      _QuickAction(
        icon: Icons.camera_alt_outlined,
        label: 'Camera',
        color: const Color(0xFFFFC300),
        onTap: () => launcher.handleVoiceCommand('camera'),
      ),
      _QuickAction(
        icon: Icons.play_circle_outline,
        label: 'YouTube',
        color: const Color(0xFFEF476F),
        onTap: () => launcher.handleVoiceCommand('youtube'),
      ),
      _QuickAction(
        icon: Icons.send_outlined,
        label: 'Telegram',
        color: const Color(0xFF00B4D8),
        onTap: () => launcher.handleVoiceCommand('telegram'),
      ),
      _QuickAction(
        icon: Icons.settings_outlined,
        label: 'Settings',
        color: const Color(0xFF8ECAE6),
        onTap: () => launcher.handleVoiceCommand('settings'),
      ),
      _QuickAction(
        icon: Icons.language,
        label: 'Chrome',
        color: const Color(0xFF7B2FBE),
        onTap: () => launcher.handleVoiceCommand('chrome'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3, height: 16,
              decoration: BoxDecoration(
                color: JarvisTheme.neonBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'QUICK LAUNCH',
              style: TextStyle(
                color: JarvisTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.2,
          children: actions.map((a) => _buildActionTile(a)).toList(),
        ),
      ],
    );
  }

  Widget _buildActionTile(_QuickAction action) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: JarvisTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: action.color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: action.color.withOpacity(0.12),
                border: Border.all(color: action.color.withOpacity(0.3)),
              ),
              child: Icon(action.icon, color: action.color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: const TextStyle(
                color: JarvisTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}
