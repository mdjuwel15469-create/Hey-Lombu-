// chat_bubble.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/chat_message.dart';
import '../utils/theme.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const ChatBubble({super.key, required this.message});

  bool get isUser => message.role == MessageRole.user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) _buildAvatar(),
          if (!isUser) const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser
                        ? const Color(0xFF003566)
                        : JarvisTheme.bgCard,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                      bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                    ),
                    border: Border.all(
                      color: isUser
                          ? JarvisTheme.neonBlue.withOpacity(0.4)
                          : JarvisTheme.border,
                    ),
                    boxShadow: isUser
                        ? [
                            BoxShadow(
                              color: JarvisTheme.neonBlue.withOpacity(0.1),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isUser)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 4),
                          child: Text(
                            'JARVIS',
                            style: TextStyle(
                              color: JarvisTheme.neonCyan,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      Text(
                        message.content,
                        style: TextStyle(
                          color: isUser
                              ? JarvisTheme.textPrimary
                              : JarvisTheme.textSecondary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (message.isVoice)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(Icons.mic, size: 10, color: JarvisTheme.textDim),
                      ),
                    Text(
                      DateFormat('hh:mm a').format(message.timestamp),
                      style: const TextStyle(
                        color: JarvisTheme.textDim,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isUser) const SizedBox(width: 8),
          if (isUser) _buildUserAvatar(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: JarvisTheme.bgCard,
        border: Border.all(color: JarvisTheme.neonBlue.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: JarvisTheme.neonBlue.withOpacity(0.2),
            blurRadius: 8,
          ),
        ],
      ),
      child: const Center(
        child: Text('J', style: TextStyle(color: JarvisTheme.neonCyan, fontSize: 14, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF003566),
        border: Border.all(color: JarvisTheme.neonBlue.withOpacity(0.4)),
      ),
      child: const Icon(Icons.person, color: JarvisTheme.neonGold, size: 16),
    );
  }
}
