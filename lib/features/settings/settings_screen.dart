import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../services/pet_engine_service.dart';
import '../../services/reelpet_bridge_service.dart';
import '../diagnostics/diagnostics_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../test_report/test_report_screen.dart';
import '../tracking_settings/tracking_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bridge = context.watch<ReelPetBridgeService>();
    final pet = context.watch<PetEngineService>();
    final status = bridge.status;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Settings & Permissions'),
        backgroundColor: AppColors.surfaceDark,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                title: const Text('Daily reel limit'),
                subtitle: Text('${pet.dailyBudget} reels across all tracked apps. Resets at local midnight.'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () async {
                  final limit = await showDialog<int>(
                    context: context,
                    builder: (_) => _LimitDialog(initial: pet.dailyBudget),
                  );
                  if (limit != null) pet.setDailyBudget(limit);
                },
              ),
            ),
            const Card(child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Earn Focus Coins and XP by finishing focus sessions. '
                  'A 15-minute session earns 30 coins and 45 XP. '
                  'Claim completed daily quests for more rewards.'),
            )),
            const SizedBox(height: 16),
            // 1. Permissions Center Card
            _buildPermissionsCard(context, bridge, status),
            const SizedBox(height: 16),

            // 2. Android 13+ Restricted Settings Helper
            _buildRestrictedSettingsCard(context, bridge),
            const SizedBox(height: 16),

            // 3. Floating Pet Overlay Settings
            _buildFloatingPetSettingsCard(context, bridge, pet),
            const SizedBox(height: 16),

            // 4. Target Platforms Configuration
            _buildTargetPlatformsCard(context, bridge),
            const SizedBox(height: 16),

            // 5. Onboarding & Tutorial Guide
            _buildOnboardingGuideCard(context),
            const SizedBox(height: 16),

            // 6. Privacy & Data Management
            _buildPrivacyAndDataCard(context, bridge, pet),
            const SizedBox(height: 16),

            // 7. Diagnostics & Verification Access
            _buildDiagnosticsAccessCard(context),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsCard(
    BuildContext context,
    ReelPetBridgeService bridge,
    MonitoringStatus status,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System Permissions',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'ReelPet requires local-only permissions to detect short-form video view changes.',
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
          ),
          const SizedBox(height: 16),

          // 1. Accessibility Service Permission
          _buildPermissionTile(
            title: 'Accessibility Service',
            description: 'Observes view transitions in Instagram, YouTube, and TikTok.',
            isGranted: status.isAccessibilityEnabled,
            actionLabel: status.isAccessibilityEnabled ? 'Configured' : 'Enable Service',
            onAction: bridge.requestAccessibility,
          ),
          const Divider(color: AppColors.borderDark, height: 24),

          // 2. Usage Stats Access
          _buildPermissionTile(
            title: 'Usage Access',
            description: 'Identifies foreground application to eliminate background false-positives.',
            isGranted: status.isUsageAccessGranted,
            actionLabel: status.isUsageAccessGranted ? 'Granted' : 'Grant Access',
            onAction: bridge.requestUsageAccess,
          ),
          const Divider(color: AppColors.borderDark, height: 24),

          // 3. Overlay (Display over other apps)
          _buildPermissionTile(
            title: 'Display Over Other Apps',
            description: 'Required for Lumi to float over reels feeds as an anti-doomscrolling companion.',
            isGranted: status.isOverlayGranted,
            actionLabel: status.isOverlayGranted ? 'Granted' : 'Grant Overlay',
            onAction: bridge.requestOverlayPermission,
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionTile({
    required String title,
    required String description,
    required bool isGranted,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isGranted
                ? AppColors.confirmed.withOpacity(0.15)
                : AppColors.rejected.withOpacity(0.15),
          ),
          child: Icon(
            isGranted ? Icons.check : Icons.priority_high,
            size: 16,
            color: isGranted ? AppColors.confirmed : AppColors.rejected,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 11, height: 1.3),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: isGranted ? AppColors.confirmed : AppColors.primaryLight,
            textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          child: Text(actionLabel),
        ),
      ],
    );
  }

  Widget _buildRestrictedSettingsCard(BuildContext context, ReelPetBridgeService bridge) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF81A1B7).withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('💡', style: TextStyle(fontSize: 18)),
              SizedBox(width: 8),
              Text(
                'Accessibility Grayed Out on Android 13/14+?',
                style: TextStyle(
                  color: Color(0xFF81A1B7),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Android 13+ restricts sideloaded APK accessibility services by default for user protection.\n'
            'Step 1: Tap the button below to open ReelPet\'s App Info screen.\n'
            'Step 2: Tap the 3 dots menu (⋮) in the top-right corner.\n'
            'Step 3: Select "Allow restricted settings" and authenticate.\n'
            'Step 4: Return to Accessibility and turn on ReelPet Detection Service.',
            style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: bridge.openAppInfoSettings,
              icon: const Icon(Icons.settings_outlined, size: 16),
              label: const Text('Open App Info (Allow Restricted Settings)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF81A1B7),
                side: const BorderSide(color: Color(0xFF81A1B7)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingPetSettingsCard(
    BuildContext context,
    ReelPetBridgeService bridge,
    PetEngineService pet,
  ) {
    final isActive = bridge.isFloatingPetActive;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Floating Pet Overlay',
                style: TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Switch(
                value: isActive,
                onChanged: (val) async {
                  if (val) {
                    final granted = await bridge.checkOverlayPermission();
                    if (!granted) {
                      await bridge.requestOverlayPermission();
                    } else {
                      await bridge.startFloatingPet();
                    }
                  } else {
                    await bridge.stopFloatingPet();
                  }
                },
                activeColor: AppColors.primaryLight,
              ),
            ],
          ),
          const Text(
            'Draws a floating Lumi character over Instagram, YouTube, and TikTok while scrolling. Draggable to any screen corner; tap to return to ReelPet.',
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 12, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetPlatformsCard(BuildContext context, ReelPetBridgeService bridge) {
    final installed = bridge.status.installedApps;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Configured Target Applications',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'ReelPet strictly observes only these short-form video packages:',
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
          ),
          const SizedBox(height: 12),

          _buildAppStatusRow(
            name: 'Instagram Reels',
            pkg: 'com.instagram.android',
            isInstalled: installed['com.instagram.android'] ?? false,
          ),
          const SizedBox(height: 8),
          _buildAppStatusRow(
            name: 'YouTube Shorts',
            pkg: 'com.google.android.youtube',
            isInstalled: installed['com.google.android.youtube'] ?? false,
          ),
          const SizedBox(height: 8),
          _buildAppStatusRow(
            name: 'TikTok',
            pkg: 'com.zhiliaoapp.musically',
            isInstalled: installed['com.zhiliaoapp.musically'] ?? false,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TrackingSettingsScreen()),
                );
              },
              icon: const Icon(Icons.analytics_outlined, size: 16),
              label: const Text('View Detection Signals & Adapter Specs'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryLight,
                side: const BorderSide(color: AppColors.borderDark),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppStatusRow({
    required String name,
    required String pkg,
    required bool isInstalled,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLightDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(color: AppColors.textPrimaryDark, fontWeight: FontWeight.bold, fontSize: 13)),
              Text(pkg, style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isInstalled
                  ? AppColors.confirmed.withOpacity(0.15)
                  : AppColors.textMutedDark.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isInstalled ? 'Installed' : 'Not Found',
              style: TextStyle(
                color: isInstalled ? AppColors.confirmed : AppColors.textMutedDark,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnboardingGuideCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('📖', style: TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Replay App Walkthrough',
                  style: TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Review Lumi\'s lore, mechanics, and setup guide.',
                  style: TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OnboardingScreen(isReplay: true)),
              );
            },
            child: const Text(
              'View Guide',
              style: TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyAndDataCard(
    BuildContext context,
    ReelPetBridgeService bridge,
    PetEngineService pet,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Privacy & Local Data',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '🛡️ 100% Local-First Guarantee:\n'
            '• Zero internet permission (ReelPet cannot connect to the internet).\n'
            '• All event counts and session records are stored in a local SQLite database on your device.\n'
            '• No external AI APIs, accounts, or cloud synchronization.',
            style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final csv = await bridge.exportEventsCsv();
                    if (context.mounted) {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: AppColors.surfaceDark,
                          title: const Text('Exported CSV Data', style: TextStyle(color: AppColors.textPrimaryDark)),
                          content: SizedBox(
                            width: double.maxFinite,
                            height: 250,
                            child: SingleChildScrollView(
                              child: Text(
                                csv.isEmpty ? 'No events recorded yet.' : csv,
                                style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 11, fontFamily: 'monospace'),
                              ),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close', style: TextStyle(color: AppColors.primaryLight)),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Export CSV'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryLight,
                    side: const BorderSide(color: AppColors.primaryLight),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: AppColors.surfaceDark,
                        title: const Text('Clear All Local Data?', style: TextStyle(color: AppColors.textPrimaryDark)),
                        content: const Text(
                          'This will reset your local database and delete all tracked reel events.',
                          style: TextStyle(color: AppColors.textSecondaryDark),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete', style: TextStyle(color: AppColors.rejected)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await bridge.clearAllData();
                      await pet.resetToDefaults();
                    }
                  },
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Clear Data'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.rejected,
                    side: const BorderSide(color: AppColors.rejected),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosticsAccessCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Technical Diagnostics & Ground Truth',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Access low-level accessibility tree events and ground-truth validation tools.',
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DiagnosticsScreen()),
                    );
                  },
                  icon: const Icon(Icons.receipt_long, size: 16),
                  label: const Text('Live Logs'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLightDark,
                    foregroundColor: AppColors.textPrimaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.borderDark),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TestReportScreen()),
                    );
                  },
                  icon: const Icon(Icons.science, size: 16),
                  label: const Text('Test Report'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLightDark,
                    foregroundColor: AppColors.textPrimaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.borderDark),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LimitDialog extends StatefulWidget {
  const _LimitDialog({required this.initial});
  final int initial;
  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  late final controller = TextEditingController(text: widget.initial.toString());
  String? error;

  void save() {
    final value = int.tryParse(controller.text.trim());
    if (value == null || value < 1 || value > 600) {
      setState(() => error = 'Enter a whole number from 1 to 600.');
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Daily reel limit'),
    content: TextField(
      controller: controller,
      autofocus: true,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: 'Reels per day (1–600)', errorText: error),
      onSubmitted: (_) => save(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: save, child: const Text('Save')),
    ],
  );
}
