import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utilities/time_formatter.dart';
import '../../services/pet_engine_service.dart';
import '../../services/reelpet_bridge_service.dart';
import '../../services/resistance_service.dart';
import '../pet/widgets/animated_pet_widget.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onNavigateToFocus;
  final VoidCallback? onNavigateToStats;

  const DashboardScreen({
    super.key,
    this.onNavigateToFocus,
    this.onNavigateToStats,
  });

  @override
  Widget build(BuildContext context) {
    final bridge = context.watch<ReelPetBridgeService>();
    final pet = context.watch<PetEngineService>();
    final resistance = context.watch<ResistanceService>();

    final totalReels = bridge.summary.totalTrackedReels;
    final budget = pet.dailyBudget;
    final remainingBudget = (budget - totalReels).clamp(0, budget);
    final totalDurationSec = bridge.summary.totalMonitoredSeconds > 0
        ? bridge.summary.totalMonitoredSeconds
        : totalReels * 30; // fallback calculation

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await bridge.refreshAll();
            await pet.refreshFromStorage();
          },
          color: AppColors.primaryLight,
          backgroundColor: AppColors.surfaceDark,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Top Bar: Greeting & Pet Stats Header
                _buildTopBar(context, pet, bridge),
                const SizedBox(height: 16),

                // 2. Active Focus Banner or Break Alert (if applicable)
                if (resistance.hasPendingBreakReminder)
                  _buildBreakAlertBanner(context, resistance),
                if (resistance.hasActiveResistanceIntervention)
                  _buildResistanceBanner(context, resistance),

                // 4. Daily Budget & Reel Consumption Progress Card
                _buildBudgetProgressCard(
                  context,
                  totalReels: totalReels,
                  budget: budget,
                  remaining: remainingBudget,
                  durationSec: totalDurationSec,
                  pet: pet,
                ),
                const SizedBox(height: 16),

                // 3. Central Pet Showcase: Lumi with Mood & Dialogue
                _buildPetShowcaseCard(context, pet, bridge),
                const SizedBox(height: 16),

                // 5. Quick Actions Row (Floating Pet, Focus, Stats)
                _buildQuickActionsRow(context, bridge, pet, resistance),
                const SizedBox(height: 16),

                // 6. App-wise Breakdown Cards (Instagram, YouTube, TikTok)
                _buildAppBreakdownSection(context, bridge),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    PetEngineService pet,
    ReelPetBridgeService bridge,
  ) {
    final isTrackingActive = bridge.status.isAccessibilityEnabled;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ReelPet Companion',
              style: TextStyle(
                color: AppColors.textPrimaryDark,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isTrackingActive ? AppColors.confirmed : AppColors.probable,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isTrackingActive ? 'Tracking Active' : 'Service Paused',
                  style: TextStyle(
                    color: isTrackingActive ? AppColors.confirmed : AppColors.probable,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            // Level Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surfaceLightDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: Row(
                children: [
                  const Text('⭐', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    'Lv. ${pet.level}',
                    style: const TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Focus Coins Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surfaceLightDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: Row(
                children: [
                  const Text('🪙', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    '${pet.focusCoins}',
                    style: const TextStyle(
                      color: Color(0xFFA0C7DF),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBreakAlertBanner(BuildContext context, ResistanceService resistance) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x3391B5CC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF91B5CC)),
      ),
      child: Row(
        children: [
          const Text('🍵', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mindful Break Suggested',
                  style: TextStyle(
                    color: Color(0xFF91B5CC),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  resistance.breakReminderMessage,
                  style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textSecondaryDark, size: 18),
            onPressed: resistance.dismissBreakReminder,
          ),
        ],
      ),
    );
  }

  Widget _buildResistanceBanner(BuildContext context, ResistanceService resistance) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x336B879C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF6B879C)),
      ),
      child: Row(
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Focus Interruption!',
                  style: TextStyle(
                    color: Color(0xFF6B879C),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Lumi notices you opened a reels app during your focus timer. Stay strong!',
                  style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            children: [
              TextButton(
                onPressed: () {
                  resistance.dismissResistanceIntervention();
                  onNavigateToFocus?.call();
                },
                child: const Text('Resume Focus', style: TextStyle(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: resistance.dismissResistanceIntervention,
                child: const Text('Dismiss', style: TextStyle(color: Color(0xFF6B879C), fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPetShowcaseCard(
    BuildContext context,
    PetEngineService pet,
    ReelPetBridgeService bridge,
  ) {
    final mood = pet.currentMood;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surfaceDark,
            AppColors.surfaceLightDark.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderDark),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22101827),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Mood Tag & Rest Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primaryLight.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('✨', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text(
                      mood.displayName,
                      style: const TextStyle(
                        color: AppColors.primaryLight,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: pet.toggleRestingMode,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: pet.isManuallyResting
                        ? const Color(0xFF52677B).withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: pet.isManuallyResting ? const Color(0xFF52677B) : AppColors.borderDark,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        pet.isManuallyResting ? Icons.bedtime : Icons.bedtime_outlined,
                        size: 14,
                        color: pet.isManuallyResting
                            ? const Color(0xFF7F9FB5)
                            : AppColors.textMutedDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        pet.isManuallyResting ? 'Resting' : 'Rest Mode',
                        style: TextStyle(
                          fontSize: 11,
                          color: pet.isManuallyResting
                              ? const Color(0xFF7F9FB5)
                              : AppColors.textMutedDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Expressive Animated Pet Widget (Lumi)
          AnimatedPetWidget(
            mood: mood,
            size: 210,
            equippedHat: pet.equippedHat,
            equippedGlasses: pet.equippedGlasses,
            equippedNeck: pet.equippedNeck,
            equippedCharm: pet.equippedCharm,
            equippedEffect: pet.equippedEffect,
            isSleeping: pet.isSleeping,
            onTap: () {
              pet.petLumi();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('💖 Lumi loved that! (+Happiness, +Friendship)'),
                  duration: Duration(milliseconds: 900),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // Contextual Speech Bubble Dialogue
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceLightDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Text(
              pet.currentDialogue,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimaryDark,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Needs Bar (Energy & Hunger)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Energy ⚡',
                          style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11),
                        ),
                        Text(
                          '${pet.energy}%',
                          style: TextStyle(
                            color: _getEnergyColor(pet.energy),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: pet.energy / 100.0,
                        minHeight: 6,
                        backgroundColor: AppColors.borderDark,
                        valueColor: AlwaysStoppedAnimation<Color>(_getEnergyColor(pet.energy)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Hunger 🍓',
                          style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11),
                        ),
                        Text(
                          '${pet.hunger}%',
                          style: TextStyle(
                            color: pet.hunger > 40 ? const Color(0xFF91B5CC) : AppColors.rejected,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: pet.hunger / 100.0,
                        minHeight: 6,
                        backgroundColor: AppColors.borderDark,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          pet.hunger > 40 ? const Color(0xFF91B5CC) : AppColors.rejected,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getEnergyColor(int energy) {
    if (energy > 60) return AppColors.confirmed;
    if (energy > 30) return AppColors.probable;
    return AppColors.rejected;
  }

  Widget _buildBudgetProgressCard(
    BuildContext context, {
    required int totalReels,
    required int budget,
    required int remaining,
    required int durationSec,
    required PetEngineService pet,
  }) {
    final isOverBudget = totalReels > budget;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text("Today's Reel Budget", textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textPrimaryDark, fontSize: 16)),
          Center(
            child: CustomPaint(
              painter: _BudgetDial(totalReels, budget),
              child: SizedBox.square(
                dimension: 160,
                child: Center(child: Text('$totalReels / $budget',
                    style: const TextStyle(fontFamily: 'serif', fontSize: 30,
                        color: AppColors.textPrimaryDark))),
              ),
            ),
          ),
          // Stat Pills: Remaining Budget & Watch Time
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLightDark,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Remaining',
                        style: TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isOverBudget ? '0 Reels Left' : '$remaining Reels',
                        style: TextStyle(
                          color: isOverBudget ? AppColors.rejected : AppColors.textPrimaryDark,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLightDark,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estimated Watch Time',
                        style: TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        TimeFormatter.formatDuration(durationSec),
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(
    BuildContext context,
    ReelPetBridgeService bridge,
    PetEngineService pet,
    ResistanceService resistance,
  ) {
    final isOverlayActive = bridge.isFloatingPetActive;

    return Row(
      children: [
        // Floating Pet Toggle
        Expanded(
          child: InkWell(
            onTap: () async {
              if (isOverlayActive) {
                await bridge.stopFloatingPet();
              } else {
                final granted = await bridge.checkOverlayPermission();
                if (!granted) {
                  await bridge.requestOverlayPermission();
                } else {
                  await bridge.startFloatingPet();
                }
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: isOverlayActive
                    ? AppColors.primaryLight.withOpacity(0.15)
                    : AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isOverlayActive ? AppColors.primaryLight : AppColors.borderDark,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isOverlayActive ? Icons.visibility : Icons.visibility_off_outlined,
                    size: 18,
                    color: isOverlayActive ? AppColors.primaryLight : AppColors.textSecondaryDark,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isOverlayActive ? 'Floating: ON' : 'Floating: OFF',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isOverlayActive ? AppColors.primaryLight : AppColors.textSecondaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Focus Session Quick Start
        Expanded(
          child: InkWell(
            onTap: onNavigateToFocus,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.timer_outlined, size: 18, color: Color(0xFF81A1B7)),
                  SizedBox(width: 6),
                  Text(
                    'Focus Session',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBreakdownSection(
    BuildContext context,
    ReelPetBridgeService bridge,
  ) {
    // Extract per-app stats from recent events or appBreakdown
    int igCount = 0;
    int ytCount = 0;
    int ttCount = 0;

    for (final app in bridge.appBreakdown) {
      final pkg = app['packageName']?.toString() ?? '';
      final count = (app['totalReels'] as num?)?.toInt() ?? 0;
      if (pkg.contains('instagram')) igCount = count;
      if (pkg.contains('youtube')) ytCount = count;
      if (pkg.contains('musically') || pkg.contains('tiktok')) ttCount = count;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'App Breakdown (Today)',
              style: TextStyle(
                color: AppColors.textPrimaryDark,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (onNavigateToStats != null)
              InkWell(
                onTap: onNavigateToStats,
                child: const Text(
                  'View All Stats →',
                  style: TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _buildAppMiniCard(
                icon: Icons.camera_alt_outlined,
                name: 'Instagram',
                count: igCount,
                color: const Color(0xFF475B6E),
                onTap: onNavigateToStats,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildAppMiniCard(
                icon: Icons.play_arrow_outlined,
                name: 'YouTube',
                count: ytCount,
                color: const Color(0xFF2D3C4C),
                onTap: onNavigateToStats,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildAppMiniCard(
                icon: Icons.music_note_outlined,
                name: 'TikTok',
                count: ttCount,
                color: const Color(0xFF92B6CD),
                onTap: onNavigateToStats,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAppMiniCard({
    required IconData icon,
    required String name,
    required int count,
    required Color color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderDark),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                color: AppColors.textSecondaryDark,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$count',
              style: const TextStyle(
                color: AppColors.textPrimaryDark,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              count == 1 ? 'reel' : 'reels',
              style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetDial extends CustomPainter {
  const _BudgetDial(this.count, this.limit);
  final int count;
  final int limit;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 8;
    final pen = Paint()..strokeWidth = 1.6;
    for (var i = 0; i < limit; i++) {
      final angle = -math.pi / 2 + 2 * math.pi * i / limit;
      pen.color = i < count ? AppColors.textPrimaryDark : AppColors.borderDark;
      canvas.drawLine(center + Offset.fromDirection(angle, radius - 7),
          center + Offset.fromDirection(angle, radius), pen);
    }
  }

  @override
  bool shouldRepaint(_BudgetDial oldDelegate) =>
      oldDelegate.count != count || oldDelegate.limit != limit;
}
