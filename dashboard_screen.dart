import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/app_provider.dart';
import '../providers/chat_provider.dart';
import '../utils/theme.dart';
import '../widgets/jarvis_orb.dart';
import '../widgets/status_card.dart';
import '../widgets/quick_actions.dart';
import 'dart:math';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: JarvisGradients.bgGrad),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Header
                _buildHeader(appProvider),

                const SizedBox(height: 20),

                // JARVIS ORB
                FadeIn(
                  duration: const Duration(milliseconds: 800),
                  child: const JarvisOrb(),
                ),

                const SizedBox(height: 24),

                // Status Row
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: StatusCard(
                            icon: Icons.battery_full,
                            label: 'Battery',
                            value: '${appProvider.batteryLevel}%',
                            color: _batteryColor(appProvider.batteryLevel),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatusCard(
                            icon: appProvider.isConnected
                                ? Icons.wifi
                                : Icons.wifi_off,
                            label: 'Network',
                            value: appProvider.isConnected ? 'Online' : 'Offline',
                            color: appProvider.isConnected
                                ? JarvisTheme.success
                                : JarvisTheme.error,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatusCard(
                            icon: Icons.access_time,
                            label: 'Time',
                            value: appProvider.currentTime,
                            color: JarvisTheme.neonBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Date
                FadeInUp(
                  delay: const Duration(milliseconds: 300),
                  child: Text(
                    appProvider.currentDate,
                    style: const TextStyle(
                      color: JarvisTheme.textSecondary,
                      fontSize: 13,
                      letterSpacing: 1,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Quick Actions
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: QuickActionsWidget(),
                  ),
                ),

                const SizedBox(height: 20),

                // Recent activity
                FadeInUp(
                  delay: const Duration(milliseconds: 500),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _RecentActivity(),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppProvider app) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'JARVIS AI',
                style: TextStyle(
                  color: JarvisTheme.neonCyan,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  shadows: [
                    Shadow(color: JarvisTheme.neonBlue, blurRadius: 10),
                  ],
                ),
              ),
              Text(
                'System Active',
                style: TextStyle(
                  color: JarvisTheme.success.withOpacity(0.8),
                  fontSize: 12,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: JarvisTheme.neonBlue.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(20),
              color: JarvisTheme.bgCard,
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: JarvisTheme.success,
                    boxShadow: [
                      BoxShadow(
                        color: JarvisTheme.success.withOpacity(0.8),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'ONLINE',
                  style: TextStyle(
                    color: JarvisTheme.success,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _batteryColor(int level) {
    if (level > 60) return JarvisTheme.success;
    if (level > 20) return JarvisTheme.neonGold;
    return JarvisTheme.error;
  }
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity();

  @override
  Widget build(BuildContext context) {
    final msgs = context.watch<ChatProvider>().messages;
    final recent = msgs.reversed.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: JarvisTheme.neonBlue,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: JarvisTheme.neonBlue.withOpacity(0.8),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'RECENT ACTIVITY',
              style: TextStyle(
                color: JarvisTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: JarvisTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: JarvisTheme.border),
            ),
            child: const Center(
              child: Text(
                'No recent activity. Say "Hey JARVIS" to start!',
                style: TextStyle(color: JarvisTheme.textDim, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ...recent.map((msg) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: JarvisTheme.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: JarvisTheme.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      msg.role.name == 'user'
                          ? Icons.person_outline
                          : Icons.smart_toy_outlined,
                      color: msg.role.name == 'user'
                          ? JarvisTheme.neonGold
                          : JarvisTheme.neonBlue,
                      size: 16,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        msg.content,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: JarvisTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}
