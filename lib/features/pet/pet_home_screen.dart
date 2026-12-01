import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utilities/time_formatter.dart';
import '../../models/coin_transaction_model.dart';
import '../../models/customization_item_model.dart';
import '../../models/food_item_model.dart';
import '../../services/pet_engine_service.dart';
import 'widgets/animated_pet_widget.dart';

class PetHomeScreen extends StatefulWidget {
  const PetHomeScreen({super.key});

  @override
  State<PetHomeScreen> createState() => _PetHomeScreenState();
}

class _PetHomeScreenState extends State<PetHomeScreen> {
  String? _feedingTreatIcon;

  @override
  Widget build(BuildContext context) {
    final pet = context.watch<PetEngineService>();
    final mood = pet.currentMood;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => pet.refreshFromStorage(),
          color: AppColors.primaryLight,
          backgroundColor: AppColors.surfaceDark,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Top Status Header (Level, XP, Coins, Quests & Trophies shortcuts)
                _buildTopHeader(context, pet),
                const SizedBox(height: 12),

                // 2. Central Pet Habitat Stage (Dynamic Backdrop, Lumi, Speech Bubble)
                _buildHabitatStage(context, pet, mood),
                const SizedBox(height: 14),

                // 3. Five Needs Indicators (Happiness, Energy, Hunger, Friendship)
                _buildNeedsMetricsGrid(context, pet),
                const SizedBox(height: 14),

                // 4. Primary Interactive Care & Activity Action Dock
                _buildCareActionDock(context, pet),
                const SizedBox(height: 14),

                // 5. Daily Quests Progress Card Banner
                _buildDailyQuestsBanner(context, pet),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- 1. TOP HEADER ---
  Widget _buildTopHeader(BuildContext context, PetEngineService pet) {
    final completedQuests = pet.dailyQuests.where((q) => q.isCompleted).length;
    final totalQuests = pet.dailyQuests.length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Level & Title Badge
        InkWell(
          onTap: () => _showLevelDetailsDialog(context, pet),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceLightDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Row(
              children: [
                const Text('⭐', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lv. ${pet.level} ${pet.currentLevelDefinition.title}',
                      style: const TextStyle(
                        color: AppColors.textPrimaryDark,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${pet.xp} XP',
                      style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Action shortcuts (Ledger, Quests, Trophies, Coins)
        Row(
          children: [
            // Daily Quests shortcut pill
            InkWell(
              onTap: () => _showDailyQuestsSheet(context, pet),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: completedQuests > 0
                      ? AppColors.primaryLight.withOpacity(0.15)
                      : AppColors.surfaceLightDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: completedQuests > 0
                        ? AppColors.primaryLight.withOpacity(0.5)
                        : AppColors.borderDark,
                  ),
                ),
                child: Row(
                  children: [
                    const Text('📜', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text(
                      '$completedQuests/$totalQuests',
                      style: TextStyle(
                        color: completedQuests > 0
                            ? AppColors.primaryLight
                            : AppColors.textSecondaryDark,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Trophies shortcut button
            IconButton(
              icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFA0C7DF), size: 20),
              tooltip: 'Achievements',
              onPressed: () => _showAchievementsSheet(context, pet),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),

            // Coins balance pill
            InkWell(
              onTap: () => _showCoinLedgerSheet(context, pet),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLightDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFA0C7DF).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Text('🪙', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 4),
                    Text(
                      '${pet.focusCoins}',
                      style: const TextStyle(
                        color: Color(0xFFA0C7DF),
                        fontSize: 13,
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
    );
  }

  // --- 2. HABITAT STAGE (Backdrop, Lumi, Speech Bubble) ---
  Widget _buildHabitatStage(
    BuildContext context,
    PetEngineService pet,
    PetMood mood,
  ) {
    final bgColors = _getBackdropColors(pet.equippedBackground);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bgColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.borderDark),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33101827),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Column(
        children: [
          // Top Row inside habitat: Background tag & Preview notice
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x42101827),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Text('🏡', style: TextStyle(fontSize: 11)),
                    const SizedBox(width: 4),
                    Text(
                      pet.equippedBackground,
                      style: const TextStyle(color: const Color(0xB3B9E5FF), fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              if (pet.isPreviewing)
                InkWell(
                  onTap: pet.revertPreview,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF91B5CC).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF91B5CC)),
                    ),
                    child: const Text(
                      'Revert Preview ✕',
                      style: TextStyle(color: Color(0xFF91B5CC), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Sleeping state alert banner
          if (pet.isSleeping)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF52677B).withOpacity(0.3),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF7F9FB5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('💤', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    'Lumi is sleeping peacefully (${TimeFormatter.formatDuration(pet.sleepDurationSeconds)})',
                    style: const TextStyle(
                      color: Color(0xFFAAD3EC),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          // Large Interactive Animated Pet Visualizer
          AnimatedPetWidget(
            mood: mood,
            size: 240,
            equippedHat: pet.equippedHat,
            equippedGlasses: pet.equippedGlasses,
            equippedNeck: pet.equippedNeck,
            equippedCharm: pet.equippedCharm,
            equippedEffect: pet.equippedEffect,
            isSleeping: pet.isSleeping,
            feedingTreat: _feedingTreatIcon,
            onFeedingComplete: () {
              if (mounted) setState(() => _feedingTreatIcon = null);
            },
            onTap: () {
              if (pet.isSleeping) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('💤 Shh... Lumi is resting and recovering energy. Tap "Wake Up" to wake them.'),
                    duration: Duration(milliseconds: 900),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else {
                pet.petLumi();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('💖 Lumi purred happily! (+Happiness, +Friendship)'),
                    duration: Duration(milliseconds: 800),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 12),

          // Dynamic Personality Speech Bubble
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceLightDark.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22101827),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              pet.currentDialogue,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimaryDark,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getBackdropColors(String bg) {
    final b = bg.toLowerCase();
    if (b.contains('cosmic')) {
      return const [Color(0xFF192232), Color(0xFF212D3D), Color(0xFF1A2534)];
    } else if (b.contains('forest')) {
      return const [Color(0xFF1B2635), Color(0xFF2C3B4B), Color(0xFF1A2534)];
    } else if (b.contains('shrine')) {
      return const [Color(0xFF1F2A3A), Color(0xFF263243), Color(0xFF1A2534)];
    } else if (b.contains('meadow')) {
      return const [Color(0xFF1D2838), Color(0xFF324152), Color(0xFF1A2534)];
    } else if (b.contains('aurora')) {
      return const [Color(0xFF222E3E), Color(0xFF506579), Color(0xFF1A2534)];
    }
    // Default: Cozy Chamber
    return const [Color(0xFF1F2A3A), Color(0xFF172030), Color(0xFF121A29)];
  }

  // --- 3. FIVE NEEDS INDICATORS ---
  Widget _buildNeedsMetricsGrid(BuildContext context, PetEngineService pet) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Lumi\'s Vitals & Needs',
                style: TextStyle(fontFamily: 'serif', 
                  color: AppColors.textPrimaryDark,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Friendship Lv. ${(pet.friendship / 20).ceil()}',
                style: const TextStyle(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildAttributeGauge(
                  label: 'Happiness',
                  value: pet.happiness,
                  icon: '💖',
                  color: const Color(0xFF7998AD),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAttributeGauge(
                  label: 'Energy',
                  value: pet.energy,
                  icon: '⚡',
                  color: pet.energy > 50 ? AppColors.confirmed : AppColors.probable,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildAttributeGauge(
                  label: 'Hunger',
                  value: pet.hunger,
                  icon: '🍓',
                  color: pet.hunger > 40 ? const Color(0xFF91B5CC) : AppColors.rejected,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAttributeGauge(
                  label: 'Friendship',
                  value: pet.friendship,
                  icon: '🤝',
                  color: const Color(0xFF98BDD5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttributeGauge({
    required String label,
    required int value,
    required String icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLightDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(icon, style: const TextStyle(fontSize: 13)),
                  const SizedBox(width: 4),
                  Text(label, style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 11)),
                ],
              ),
              Text(
                '$value%',
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (value / 100.0).clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: AppColors.borderDark,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  // --- 4. PRIMARY CARE ACTION DOCK ---
  Widget _buildCareActionDock(BuildContext context, PetEngineService pet) {
    return Row(
      children: [
        // Feed Button
        Expanded(
          child: _buildActionButton(
            label: 'Feed',
            icon: '🍓',
            color: const Color(0xFF7D9CB2),
            onTap: () => _showFeedingSheet(context, pet),
          ),
        ),
        const SizedBox(width: 8),

        // Sleep / Wake Button
        Expanded(
          child: _buildActionButton(
            label: pet.isSleeping ? 'Wake Up' : 'Rest / Sleep',
            icon: pet.isSleeping ? '☀️' : '💤',
            color: const Color(0xFF7F9FB5),
            onTap: () {
              pet.toggleRestingMode();
            },
          ),
        ),
        const SizedBox(width: 8),

        // Pet / Play Button
        Expanded(
          child: _buildActionButton(
            label: 'Pet',
            icon: '✨',
            color: const Color(0xFFA0C7DF),
            onTap: pet.petLumi,
          ),
        ),
        const SizedBox(width: 8),

        // Wardrobe Button
        Expanded(
          child: _buildActionButton(
            label: 'Wardrobe',
            icon: '👗',
            color: const Color(0xFF98BDD5),
            onTap: () => _showWardrobeSheet(context, pet),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required String icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 5. DAILY QUESTS BANNER ---
  Widget _buildDailyQuestsBanner(BuildContext context, PetEngineService pet) {
    final quests = pet.dailyQuests;
    final unclaimed = quests.where((q) => q.isCompleted && !q.isClaimed).length;

    return InkWell(
      onTap: () => _showDailyQuestsSheet(context, pet),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: unclaimed > 0 ? AppColors.primaryLight : AppColors.borderDark,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('📜', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Daily Focus Quests',
                        style: TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (unclaimed > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.confirmed,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$unclaimed ready!',
                            style: const TextStyle(color: const Color(0xDD101827), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Complete daily mindfulness tasks to earn bonus coins & XP',
                    style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppColors.textMutedDark, size: 14),
          ],
        ),
      ),
    );
  }

  // --- MODAL 1: INTERACTIVE FEEDING & TREATS SHEET ---
  void _showFeedingSheet(BuildContext context, PetEngineService pet) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(20),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Pantry & Treats',
                        style: TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          const Text('🪙', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 4),
                          Text(
                            '${pet.focusCoins}',
                            style: const TextStyle(
                              color: Color(0xFFA0C7DF),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Feed Lumi delicious snacks to restore hunger, energy and boost XP',
                    style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: ListView.separated(
                      itemCount: FoodItem.defaultFoods.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final food = FoodItem.defaultFoods[idx];
                        final count = pet.foodInventory[food.id] ?? 0;
                        final isUnlocked = pet.level >= food.unlockLevel;

                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLightDark,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderDark),
                          ),
                          child: Row(
                            children: [
                              Text(food.icon, style: const TextStyle(fontSize: 32)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          food.name,
                                          style: const TextStyle(
                                            color: AppColors.textPrimaryDark,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.borderDark,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'Owned: $count',
                                            style: const TextStyle(color: AppColors.primaryLight, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '+${food.hungerRestore} Hunger  +${food.energyRestore}⚡  +${food.xpReward} XP',
                                      style: const TextStyle(color: Color(0xFF91B5CC), fontSize: 11, fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      food.description,
                                      style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),

                              Column(
                                children: [
                                  if (count > 0)
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        setState(() {
                                          _feedingTreatIcon = food.icon;
                                        });
                                        pet.feedFood(food);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryLight,
                                        foregroundColor: AppColors.textPrimaryLight,
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      child: const Text('Feed', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    )
                                  else if (isUnlocked)
                                    OutlinedButton(
                                      onPressed: pet.focusCoins >= food.cost
                                          ? () {
                                              pet.buyFoodItem(food);
                                              setSheetState(() {});
                                            }
                                          : null,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFFA0C7DF),
                                        side: const BorderSide(color: Color(0xFFA0C7DF)),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      child: Text('Buy (${food.cost}🪙)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    )
                                  else
                                    Text(
                                      'Lv. ${food.unlockLevel}',
                                      style: const TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- MODAL 2: WARDROBE & CUSTOMIZATION STUDIO ---
  void _showWardrobeSheet(BuildContext context, PetEngineService pet) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DefaultTabController(
          length: CustomizationCategory.values.length,
          child: Container(
            padding: const EdgeInsets.all(20),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Enchanted Wardrobe',
                      style: TextStyle(
                        color: AppColors.textPrimaryDark,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text(
                          '${pet.focusCoins}',
                          style: const TextStyle(
                            color: Color(0xFFA0C7DF),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Category Tabs
                TabBar(
                  isScrollable: true,
                  indicatorColor: AppColors.primaryLight,
                  labelColor: AppColors.primaryLight,
                  unselectedLabelColor: AppColors.textMutedDark,
                  tabAlignment: TabAlignment.start,
                  tabs: CustomizationCategory.values.map((cat) {
                    return Tab(text: '${cat.icon} ${cat.displayName}');
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Category Tab Views
                Expanded(
                  child: TabBarView(
                    children: CustomizationCategory.values.map((cat) {
                      final items = CustomizationItem.getByCategory(cat);
                      return ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final item = items[idx];
                          final isUnlocked = pet.isItemUnlocked(item);
                          final isEquipped = _isItemCurrentlyEquipped(pet, item);

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLightDark,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isEquipped ? AppColors.primaryLight : AppColors.borderDark,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(item.icon, style: const TextStyle(fontSize: 28)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          color: AppColors.textPrimaryDark,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        item.description,
                                        style: const TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                Row(
                                  children: [
                                    // Preview button
                                    TextButton(
                                      onPressed: () => pet.previewItem(item),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.textSecondaryDark,
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                      ),
                                      child: const Text('Preview', style: TextStyle(fontSize: 11)),
                                    ),

                                    // Equip / Buy button
                                    if (isEquipped)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          'Equipped',
                                          style: TextStyle(color: AppColors.primaryLight, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      )
                                    else if (isUnlocked)
                                      ElevatedButton(
                                        onPressed: () => pet.equipItem(item),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primaryLight,
                                          foregroundColor: AppColors.textPrimaryLight,
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        child: const Text('Equip', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                      )
                                    else
                                      OutlinedButton(
                                        onPressed: pet.focusCoins >= item.cost
                                            ? () => pet.buyCustomizationItem(item)
                                            : null,
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(0xFFA0C7DF),
                                          side: const BorderSide(color: Color(0xFFA0C7DF)),
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        child: Text(
                                          'Unlock (${item.cost}🪙)',
                                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _isItemCurrentlyEquipped(PetEngineService pet, CustomizationItem item) {
    switch (item.category) {
      case CustomizationCategory.hat:
        return pet.equippedHat == item.name;
      case CustomizationCategory.glasses:
        return pet.equippedGlasses == item.name;
      case CustomizationCategory.neck:
        return pet.equippedNeck == item.name;
      case CustomizationCategory.charm:
        return pet.equippedCharm == item.name;
      case CustomizationCategory.effect:
        return pet.equippedEffect == item.name;
      case CustomizationCategory.background:
        return pet.equippedBackground == item.name;
    }
  }

  // --- MODAL 3: DAILY QUESTS SHEET ---
  void _showDailyQuestsSheet(BuildContext context, PetEngineService pet) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daily Mindfulness Quests',
                    style: TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('Resets at midnight', style: TextStyle(color: AppColors.textMutedDark, fontSize: 11)),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Complete daily habits to earn bonus coins and level up Lumi',
                style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: ListView.separated(
                  itemCount: pet.dailyQuests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final quest = pet.dailyQuests[idx];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLightDark,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: quest.isCompleted ? AppColors.confirmed : AppColors.borderDark,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(quest.icon, style: const TextStyle(fontSize: 22)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  quest.title,
                                  style: const TextStyle(
                                    color: AppColors.textPrimaryDark,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (quest.isClaimed)
                                const Text('Claimed ✓', style: TextStyle(color: AppColors.textMutedDark, fontSize: 11, fontWeight: FontWeight.bold))
                              else if (quest.isCompleted)
                                ElevatedButton(
                                  onPressed: () => pet.claimDailyQuest(quest.questId),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.confirmed,
                                    foregroundColor: const Color(0xDD101827),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Claim', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                )
                              else
                                Text(
                                  '${quest.currentValue}/${quest.targetValue}',
                                  style: const TextStyle(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            quest.description,
                            style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 11),
                          ),
                          const SizedBox(height: 8),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: quest.progressRatio,
                                    minHeight: 5,
                                    backgroundColor: AppColors.borderDark,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      quest.isCompleted ? AppColors.confirmed : AppColors.primaryLight,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '+${quest.rewardCoins}🪙 +${quest.rewardXp}XP',
                                style: const TextStyle(color: Color(0xFFA0C7DF), fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- MODAL 4: ACHIEVEMENTS SHEET ---
  void _showAchievementsSheet(BuildContext context, PetEngineService pet) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Mindfulness Trophies & Milestones',
                style: TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Long-term accomplishments on your journey away from doomscrolling',
                style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: ListView.separated(
                  itemCount: pet.achievements.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final ach = pet.achievements[idx];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLightDark,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: ach.isUnlocked ? const Color(0xFFA0C7DF) : AppColors.borderDark,
                        ),
                      ),
                      child: Row(
                        children: [
                          Opacity(
                            opacity: ach.isUnlocked ? 1.0 : 0.4,
                            child: Text(ach.icon, style: const TextStyle(fontSize: 28)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      ach.title,
                                      style: TextStyle(
                                        color: ach.isUnlocked ? AppColors.textPrimaryDark : AppColors.textMutedDark,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (ach.isUnlocked) ...[
                                      const SizedBox(width: 6),
                                      const Icon(Icons.check_circle, color: Color(0xFFA0C7DF), size: 14),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ach.description,
                                  style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+${ach.rewardCoins}🪙',
                            style: TextStyle(
                              color: ach.isUnlocked ? const Color(0xFFA0C7DF) : AppColors.textMutedDark,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- MODAL 5: COIN TRANSACTION LEDGER SHEET ---
  void _showCoinLedgerSheet(BuildContext context, PetEngineService pet) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Coin Transaction Ledger',
                    style: TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Balance: ${pet.focusCoins} 🪙',
                    style: const TextStyle(color: Color(0xFFA0C7DF), fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Complete audit history of all earned and spent focus coins',
                style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: pet.transactions.isEmpty
                    ? const Center(
                        child: Text(
                          'No coin transactions recorded yet.\nComplete focus blocks or daily quests to earn coins!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textMutedDark, height: 1.4),
                        ),
                      )
                    : ListView.separated(
                        itemCount: pet.transactions.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final tx = pet.transactions[idx];
                          final isEarned = tx.type == TransactionType.earned;

                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLightDark,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderDark),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.reason,
                                      style: const TextStyle(
                                        color: AppColors.textPrimaryDark,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      tx.formattedDate,
                                      style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${isEarned ? '+' : '-'}${tx.amount} 🪙',
                                  style: TextStyle(
                                    color: isEarned ? AppColors.confirmed : const Color(0xFF7D9CB2),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- DIALOG: LEVEL DETAILS & MILESTONES ---
  void _showLevelDetailsDialog(BuildContext context, PetEngineService pet) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Level ${pet.level}: ${pet.currentLevelDefinition.title}',
            style: const TextStyle(color: AppColors.textPrimaryDark, fontSize: 17),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total XP: ${pet.xp}',
                style: const TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (pet.nextLevelDefinition != null) ...[
                Text(
                  'Next Level: Level ${pet.nextLevelDefinition!.level} (${pet.nextLevelDefinition!.title})',
                  style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
                ),
                Text(
                  'Unlocks: ${pet.nextLevelDefinition!.unlockName}',
                  style: const TextStyle(color: Color(0xFFA0C7DF), fontSize: 12),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pet.currentLevelProgress,
                    minHeight: 6,
                    backgroundColor: AppColors.borderDark,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
                  ),
                ),
              ] else ...[
                const Text('Max Level Reached! You are an Eternal Starweaver!', style: TextStyle(color: Color(0xFFA0C7DF))),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close', style: TextStyle(color: AppColors.primaryLight)),
            ),
          ],
        );
      },
    );
  }
}
