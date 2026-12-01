import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/reelpet_bridge_service.dart';

class TrackingSettingsScreen extends StatelessWidget {
  const TrackingSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bridge = context.watch<ReelPetBridgeService>();
    final status = bridge.status;
    final limitations = bridge.technicalLimitations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracking & Permissions Settings'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('System Permissions', style: AppTypography.headingMedium(color: AppColors.textPrimaryDark)),
            const SizedBox(height: 6),
            Text(
              'ReelPet requires these permissions to detect short-video viewports and foreground app packages.',
              style: AppTypography.caption(color: AppColors.textSecondaryDark),
            ),
            const SizedBox(height: 16),

            // Accessibility Permission
            _buildPermissionCard(
              title: 'Android Accessibility Service',
              description: 'Required to detect short-form video viewports and scroll events in Instagram, YouTube & TikTok.',
              isGranted: status.isAccessibilityEnabled,
              icon: Icons.accessibility_new_rounded,
              onAction: () => bridge.requestAccessibility(),
            ),
            const SizedBox(height: 12),

            // Usage Stats Permission
            _buildPermissionCard(
              title: 'Usage Access Permission',
              description: 'Required to identify active foreground applications and cross-verify session continuity.',
              isGranted: status.isUsageAccessGranted,
              icon: Icons.data_usage_rounded,
              onAction: () => bridge.requestUsageAccess(),
            ),
            const SizedBox(height: 24),

            Text('Target Application Adapters', style: AppTypography.headingMedium(color: AppColors.textPrimaryDark)),
            const SizedBox(height: 14),

            _buildAdapterCard(
              appName: 'Instagram Reels',
              packageName: 'com.instagram.android',
              adapterName: 'InstagramAdapter',
              isInstalled: status.installedApps['com.instagram.android'] ?? false,
              signals: ['reel_viewer', 'layout_clips_viewer', 'clips_author_anchor', 'audio_track_title'],
              limitations: limitations['Instagram Reels'] ?? [
                'View IDs frequently obfuscated in weekly releases.',
                'Fling scroll throttling by app.',
              ],
            ),
            const SizedBox(height: 14),

            _buildAdapterCard(
              appName: 'YouTube Shorts',
              packageName: 'com.google.android.youtube',
              adapterName: 'YouTubeAdapter',
              isInstalled: status.installedApps['com.google.android.youtube'] ?? false,
              signals: ['reel_player_page', 'shorts_container', 'sound_metadata_anchor', 'remix button'],
              limitations: limitations['YouTube Shorts'] ?? [
                'Dynamic A/B layout experiments.',
                'Pre-cached video scroll settle delays.',
              ],
            ),
            const SizedBox(height: 14),

            _buildAdapterCard(
              appName: 'TikTok',
              packageName: 'com.zhiliaoapp.musically',
              adapterName: 'TikTokAdapter',
              isInstalled: status.installedApps['com.zhiliaoapp.musically'] ?? false,
              signals: ['viewpager', 'vertical_viewpager', 'music_title', 'interaction anchors'],
              limitations: limitations['TikTok'] ?? [
                'OpenGL / Vulkan custom render surfaces omit caption views from accessibility trees.',
                'Live streams embed in main pager feed.',
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionCard({
    required String title,
    required String description,
    required bool isGranted,
    required IconData icon,
    required VoidCallback onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isGranted ? AppColors.success.withOpacity(0.5) : AppColors.danger.withOpacity(0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isGranted ? AppColors.success : AppColors.danger).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isGranted ? AppColors.success : AppColors.danger, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: AppTypography.bodyMedium(color: AppColors.textPrimaryDark, weight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    Icon(
                      isGranted ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      size: 14,
                      color: isGranted ? AppColors.success : AppColors.danger,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(description, style: AppTypography.caption(color: AppColors.textSecondaryDark)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (!isGranted)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: const Color(0xFFB9E5FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: onAction,
              child: const Text('Grant'),
            ),
        ],
      ),
    );
  }

  Widget _buildAdapterCard({
    required String appName,
    required String packageName,
    required String adapterName,
    required bool isInstalled,
    required List<String> signals,
    required List<String> limitations,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(appName, style: AppTypography.bodyLarge(color: AppColors.textPrimaryDark, weight: FontWeight.w700)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (isInstalled ? AppColors.success : AppColors.warning).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isInstalled ? 'INSTALLED' : 'NOT INSTALLED',
                  style: AppTypography.badge(color: isInstalled ? AppColors.success : AppColors.warning),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Adapter: $adapterName | Package: $packageName', style: AppTypography.caption(color: AppColors.textMutedDark)),
          const SizedBox(height: 10),
          Text('Signals Inspected:', style: AppTypography.caption(color: AppColors.accent, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: signals.map((s) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(s, style: const TextStyle(fontSize: 10, color: AppColors.textSecondaryDark, fontFamily: 'monospace')),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Text('Known Technical Limitations:', style: AppTypography.caption(color: AppColors.warning, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: limitations.map((l) => Text('• $l', style: AppTypography.caption(color: AppColors.textSecondaryDark))).toList(),
          ),
        ],
      ),
    );
  }
}

