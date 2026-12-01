import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../services/pet_engine_service.dart';
import '../../services/reelpet_bridge_service.dart';
import '../pet/widgets/animated_pet_widget.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback? onFinish;
  final bool isReplay;

  const OnboardingScreen({
    super.key,
    this.onFinish,
    this.isReplay = false,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_onboarding', true);

    if (widget.onFinish != null) {
      widget.onFinish!();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bridge = context.watch<ReelPetBridgeService>();
    final pet = context.watch<PetEngineService>();
    final status = bridge.status;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Skip or Close
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ReelPet Brand Tag
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryLight.withOpacity(0.15),
                        ),
                        child: const Text('🐾', style: TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'ReelPet Guide',
                        style: TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      widget.isReplay ? 'Close' : 'Skip',
                      style: const TextStyle(
                        color: AppColors.textMutedDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main Page Content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                children: [
                  _buildSlide1MeetLumi(context, pet),
                  _buildSlide2Permissions(context, bridge, status),
                  _buildSlide3BudgetAndGoal(context, pet, bridge),
                ],
              ),
            ),

            // Bottom Indicators and Next Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Dot Indicators
                  Row(
                    children: List.generate(3, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.primaryLight : AppColors.borderDark,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),

                  // Next / Start Button
                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: AppColors.textPrimaryLight,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentPage == 2
                              ? (widget.isReplay ? 'Finish Review' : 'Begin Adventure')
                              : 'Next',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          _currentPage == 2 ? Icons.check : Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- SLIDE 1: MEET LUMI ---
  Widget _buildSlide1MeetLumi(BuildContext context, PetEngineService pet) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          const SizedBox(height: 10),
          AnimatedPetWidget(
            mood: PetMood.happy,
            size: 210,
            equippedHat: pet.equippedHat,
            equippedCharm: pet.equippedCharm,
            onTap: () => pet.petLumi(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Meet Lumi ✨',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'The Enchanted Furling Companion',
            style: TextStyle(
              color: AppColors.primaryLight,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: const Text(
              'Lumi is a magical creature whose energy directly reflects your short-form video habits.\n\n'
              '• Every reel you watch on Instagram, YouTube, or TikTok gently drains Lumi\'s starlight runes.\n'
              '• Taking breaks and focusing restores Lumi\'s glow, unlocking special rewards, hats, and charms!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondaryDark,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Tap Lumi anytime to pet and cheer them up!',
            style: TextStyle(
              color: AppColors.textMutedDark,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // --- SLIDE 2: PERMISSIONS & PRIVACY ---
  Widget _buildSlide2Permissions(
    BuildContext context,
    ReelPetBridgeService bridge,
    MonitoringStatus status,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '100% Local-First Privacy 🛡️',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'ReelPet requires NO INTERNET access. All detection runs entirely on your phone.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMutedDark,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),

          // Accessibility Service Tile
          _buildPermissionSetupCard(
            title: '1. Accessibility Service',
            description: 'Inspects view transitions inside Instagram, YouTube Shorts, and TikTok to count swipe events.',
            isGranted: status.isAccessibilityEnabled,
            actionLabel: 'Enable',
            onTap: bridge.requestAccessibility,
            note: 'Android 13+? Tap "Restricted settings" in App Info if grayed out.',
          ),
          const SizedBox(height: 12),

          // Usage Access Tile
          _buildPermissionSetupCard(
            title: '2. Usage Stats Access',
            description: 'Identifies active foreground app to prevent false positives when apps run in background.',
            isGranted: status.isUsageAccessGranted,
            actionLabel: 'Grant',
            onTap: bridge.requestUsageAccess,
          ),
          const SizedBox(height: 12),

          // Overlay Permission Tile (Optional)
          _buildPermissionSetupCard(
            title: '3. Floating Pet Overlay (Optional)',
            description: 'Allows Lumi to float gently over short-video apps as a draggable visual reminder.',
            isGranted: status.isOverlayGranted,
            actionLabel: 'Grant',
            onTap: bridge.requestOverlayPermission,
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionSetupCard({
    required String title,
    required String description,
    required bool isGranted,
    required String actionLabel,
    required VoidCallback onTap,
    String? note,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isGranted ? AppColors.confirmed.withOpacity(0.5) : AppColors.borderDark,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isGranted)
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.confirmed, size: 16),
                    SizedBox(width: 4),
                    Text('Active', style: TextStyle(color: AppColors.confirmed, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                )
              else
                ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLightDark,
                    foregroundColor: AppColors.primaryLight,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: AppColors.primaryLight),
                    ),
                  ),
                  child: Text(actionLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 11, height: 1.3),
          ),
          if (note != null && !isGranted) ...[
            const SizedBox(height: 6),
            Text(
              '💡 $note',
              style: const TextStyle(color: Color(0xFF81A1B7), fontSize: 10, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  // --- SLIDE 3: DAILY BUDGET & GOAL CALIBRATION ---
  Widget _buildSlide3BudgetAndGoal(
    BuildContext context,
    PetEngineService pet,
    ReelPetBridgeService bridge,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Calibrate Your Daily Goal 🎯',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'How many reels would you like to limit yourself to each day?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMutedDark,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),

          // Budget Slider Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Column(
              children: [
                Text(
                  '${pet.dailyBudget} Reels / Day',
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '≈ ${(pet.dailyBudget * 30 / 60).round()} minutes of daily watch time',
                  style: const TextStyle(color: AppColors.textMutedDark, fontSize: 12),
                ),
                const SizedBox(height: 16),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primaryLight,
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
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('1', style: TextStyle(color: AppColors.textMutedDark, fontSize: 10)),
                    Text('50 (Moderate)', style: TextStyle(color: AppColors.textMutedDark, fontSize: 10)),
                    Text('600', style: TextStyle(color: AppColors.textMutedDark, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Floating Pet Companion Toggle Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Enable Floating Pet Companion',
                        style: TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Lumi will float over short-video apps while you scroll.',
                        style: TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: bridge.isFloatingPetActive,
                  activeColor: AppColors.primaryLight,
                  onChanged: (val) async {
                    if (val) {
                      final ok = await bridge.checkOverlayPermission();
                      if (!ok) {
                        await bridge.requestOverlayPermission();
                      } else {
                        await bridge.startFloatingPet();
                      }
                    } else {
                      await bridge.stopFloatingPet();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'You can adjust your budget, cosmetics, and settings anytime under the Settings tab.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
