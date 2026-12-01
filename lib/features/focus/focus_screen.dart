import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utilities/time_formatter.dart';
import '../../services/pet_engine_service.dart';
import '../../services/resistance_service.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final resistance = context.watch<ResistanceService>();
    final pet = context.watch<PetEngineService>();

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Focus & Resistance'),
        backgroundColor: AppColors.surfaceDark,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Focus Timer Card (Pomodoro)
            _buildFocusTimerCard(context, resistance),
            const SizedBox(height: 16),

            // 2. Daily Reel Budget Settings Card
            _buildBudgetControlCard(context, pet),
            const SizedBox(height: 16),

            // 3. Break Reminder Settings Card
            _buildBreakReminderCard(context, resistance),
            const SizedBox(height: 16),

            // 4. Resistance Intervention Controls
            _buildInterventionSettingsCard(context, resistance),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusTimerCard(BuildContext context, ResistanceService resistance) {
    final state = resistance.focusState;
    final isRunning = state == FocusSessionState.running;
    final isPaused = state == FocusSessionState.paused;
    final remainingSec = resistance.remainingFocusSeconds;
    final progress = resistance.focusProgress;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Focus Session',
                style: TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isRunning
                      ? AppColors.confirmed.withOpacity(0.15)
                      : isPaused
                          ? AppColors.probable.withOpacity(0.15)
                          : AppColors.surfaceLightDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isRunning
                      ? 'FOCUSING'
                      : isPaused
                          ? 'PAUSED'
                          : 'READY',
                  style: TextStyle(
                    color: isRunning
                        ? AppColors.confirmed
                        : isPaused
                            ? AppColors.probable
                            : AppColors.textMutedDark,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Circular or Stylized Countdown Display
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 170,
                height: 170,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  backgroundColor: AppColors.borderDark,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    TimeFormatter.formatDuration(remainingSec),
                    style: const TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Remaining',
                    style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Duration Selector Pills (When idle)
          if (state == FocusSessionState.idle)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [15, 25, 45, 60].map((mins) {
                final isSelected = resistance.targetFocusDurationSeconds == mins * 60;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text('${mins}m'),
                    selected: isSelected,
                    onSelected: (_) => resistance.setFocusDuration(mins),
                    selectedColor: AppColors.primaryLight.withOpacity(0.25),
                    backgroundColor: AppColors.surfaceLightDark,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primaryLight : AppColors.textSecondaryDark,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 16),

          // Timer Controls
          Row(
            children: [
              if (isRunning) ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: resistance.pauseFocusSession,
                    icon: const Icon(Icons.pause, size: 18),
                    label: const Text('Pause'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF91B5CC),
                      foregroundColor: const Color(0xDD101827),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: resistance.stopFocusSession,
                    icon: const Icon(Icons.stop, size: 18),
                    label: const Text('Stop'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.rejected,
                      side: const BorderSide(color: AppColors.rejected),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ] else if (isPaused) ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: resistance.startFocusSession,
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Resume'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: AppColors.textPrimaryLight,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: resistance.stopFocusSession,
                    icon: const Icon(Icons.stop, size: 18),
                    label: const Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textMutedDark,
                      side: const BorderSide(color: AppColors.borderDark),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: resistance.startFocusSession,
                    icon: const Icon(Icons.play_arrow, size: 20),
                    label: const Text('Start Focus Session', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: AppColors.textPrimaryLight,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetControlCard(BuildContext context, PetEngineService pet) {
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
                'Daily Reel Budget',
                style: TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${pet.dailyBudget} Reels / day',
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Calibrates Lumi\'s energy burn rate. Reaching this limit puts Lumi to sleep.',
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
          ),
          const SizedBox(height: 12),

          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primaryLight,
              inactiveTrackColor: AppColors.borderDark,
              thumbColor: AppColors.primaryLight,
              overlayColor: AppColors.primaryLight.withOpacity(0.2),
            ),
            child: Slider(
              value: pet.dailyBudget.toDouble(),
              min: 1,
              max: 600,
              divisions: 599,
              label: '${pet.dailyBudget} reels',
              onChanged: (val) => pet.setDailyBudget(val.round()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakReminderCard(BuildContext context, ResistanceService resistance) {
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
                'Session Break Reminders',
                style: TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Switch(
                value: resistance.breakRemindersEnabled,
                onChanged: (val) => resistance.updateSettings(breakReminders: val),
                activeColor: AppColors.primaryLight,
              ),
            ],
          ),
          const Text(
            'Gentle reminders when continuous scrolling exceeds threshold',
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
          ),
          const SizedBox(height: 14),

          if (resistance.breakRemindersEnabled) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Alert threshold', style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13)),
                Text(
                  'Every ${resistance.sessionReelLimit} reels',
                  style: const TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF91B5CC),
                thumbColor: const Color(0xFF91B5CC),
              ),
              child: Slider(
                value: resistance.sessionReelLimit.toDouble(),
                min: 5,
                max: 40,
                divisions: 7,
                label: '${resistance.sessionReelLimit} reels',
                onChanged: (val) => resistance.updateSettings(sessionLimit: val.round()),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInterventionSettingsCard(BuildContext context, ResistanceService resistance) {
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
                'Focus Session Resistance',
                style: TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Switch(
                value: resistance.focusInterventionEnabled,
                onChanged: (val) => resistance.updateSettings(focusIntervention: val),
                activeColor: AppColors.primaryLight,
              ),
            ],
          ),
          const Text(
            'Displays an immediate gentle pause reminder if target short-video apps are opened while a focus timer is active. Completely transparent and easy to dismiss.',
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 12, height: 1.35),
          ),
        ],
      ),
    );
  }
}
