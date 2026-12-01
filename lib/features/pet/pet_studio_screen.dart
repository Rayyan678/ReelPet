import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/customization_item_model.dart';
import '../../services/pet_engine_service.dart';
import 'widgets/animated_pet_widget.dart';

class PetStudioScreen extends StatelessWidget {
  const PetStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pet = context.watch<PetEngineService>();
    final mood = pet.currentMood;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Pet Studio'),
        backgroundColor: AppColors.surfaceDark,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceLightDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Row(
              children: [
                const Text('🪙', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  '${pet.focusCoins}',
                  style: const TextStyle(
                    color: Color(0xFFA0C7DF),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await pet.refreshFromStorage();
        },
        color: AppColors.primaryLight,
        backgroundColor: AppColors.surfaceDark,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Pet Companion Showcase Card
              _buildShowcaseCard(context, pet, mood),
              const SizedBox(height: 16),

              // 2. Interactive Pet Care Actions
              _buildCareActionsCard(context, pet),
              const SizedBox(height: 16),

              // 3. Wardrobe & Accessories
              _buildWardrobeCard(context, pet),
              const SizedBox(height: 16),

              // 4. Creature Lore & Biography
              _buildCreatureLoreCard(context),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShowcaseCard(
    BuildContext context,
    PetEngineService pet,
    PetMood mood,
  ) {
    final nextLevelDef = pet.nextLevelDefinition;
    final nextLevelXp = nextLevelDef?.requiredTotalXp ?? pet.currentLevelDefinition.requiredTotalXp;
    final xpProgress = pet.currentLevelProgress;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderDark),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33101827),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Name and Species Title
          Text(
            pet.petName,
            style: const TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'The Enchanted Furling',
            style: TextStyle(color: AppColors.primaryLight, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 14),

          // Big Interactive Pet Visualizer
          AnimatedPetWidget(
            mood: mood,
            size: 230,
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
                  content: Text('💖 Lumi enjoyed your gentle pets! (+3 XP)'),
                  duration: Duration(milliseconds: 900),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // Mood Tag & Narrative
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceLightDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('✨', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      mood.displayName,
                      style: const TextStyle(
                        color: AppColors.primaryLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  mood.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondaryDark,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Level & XP Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Level ${pet.level} • ${pet.currentLevelDefinition.title}',
                style: const TextStyle(color: AppColors.textPrimaryDark, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                '${pet.xp} / $nextLevelXp XP',
                style: const TextStyle(color: AppColors.textMutedDark, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: xpProgress,
              minHeight: 8,
              backgroundColor: AppColors.borderDark,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
            ),
          ),
          const SizedBox(height: 14),

          // Energy & Happiness Metrics
          Row(
            children: [
              Expanded(
                child: _buildStatBox(
                  label: 'Energy',
                  value: '${pet.energy}%',
                  icon: '⚡',
                  color: pet.energy > 50 ? AppColors.confirmed : AppColors.probable,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatBox(
                  label: 'Happiness',
                  value: '${pet.happiness}%',
                  icon: '💖',
                  color: const Color(0xFF7998AD),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String label,
    required String value,
    required String icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLightDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textMutedDark, fontSize: 11)),
              Text(
                value,
                style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCareActionsCard(BuildContext context, PetEngineService pet) {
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
            'Care Interactions',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    pet.petLumi();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('💖 Lumi purred happily! (+5 Happiness, +3 XP)'),
                        duration: Duration(milliseconds: 900),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Text('✨', style: TextStyle(fontSize: 16)),
                  label: const Text('Pet Lumi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLightDark,
                    foregroundColor: AppColors.textPrimaryDark,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.borderDark),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    final fed = pet.feedFocusBerry();
                    if (fed) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🍓 Fed a Focus Berry! (+15 Hunger, +10 Energy)'),
                          duration: Duration(milliseconds: 900),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Need 10 Focus Coins to buy a snack! Complete focus sessions to earn coins.'),
                          duration: Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  icon: const Text('🍓', style: TextStyle(fontSize: 16)),
                  label: Text(
                    (pet.foodInventory['focus_berry'] ?? 0) > 0
                        ? 'Snack (${pet.foodInventory['focus_berry']} left)'
                        : 'Snack (10🪙)',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLightDark,
                    foregroundColor: AppColors.textPrimaryDark,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.borderDark),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Rest mode toggle button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: pet.toggleRestingMode,
              icon: Icon(
                pet.isManuallyResting ? Icons.wb_sunny_outlined : Icons.bedtime_outlined,
                color: const Color(0xFF7F9FB5),
              ),
              label: Text(
                pet.isManuallyResting ? 'Wake Lumi Up' : 'Put Lumi to Rest (Fast Energy Recharge)',
                style: const TextStyle(color: Color(0xFF7F9FB5)),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF7F9FB5)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWardrobeCard(BuildContext context, PetEngineService pet) {
    final hats = CustomizationItem.allItems.where((i) => i.category == CustomizationCategory.hat).toList();
    final charms = CustomizationItem.allItems.where((i) => i.category == CustomizationCategory.charm).toList();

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
            'Enchanted Wardrobe',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Equip mystical hats and charms unlocked with saved screen time coins',
            style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
          ),
          const SizedBox(height: 14),

          // Hats Section
          const Text(
            'Headwear',
            style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: hats.map((item) {
                final isSelected = pet.equippedHat == item.name;
                final isUnlocked = pet.isItemUnlocked(item);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Text(item.icon, style: const TextStyle(fontSize: 12)),
                    label: Text(
                      item.name + (isUnlocked ? '' : ' (🔒 Lv.${item.unlockLevel})'),
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      if (isUnlocked) {
                        pet.equipItem(item);
                      } else {
                        final bought = pet.buyCustomizationItem(item);
                        if (!bought) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Reach Level ${item.unlockLevel} or save ${item.cost}🪙 to unlock ${item.name}!'),
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
                    selectedColor: AppColors.primaryLight.withOpacity(0.2),
                    backgroundColor: AppColors.surfaceLightDark,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primaryLight : AppColors.textSecondaryDark,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Charms Section
          const Text(
            'Amulets & Charms',
            style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: charms.map((item) {
                final isSelected = pet.equippedCharm == item.name;
                final isUnlocked = pet.isItemUnlocked(item);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Text(item.icon, style: const TextStyle(fontSize: 12)),
                    label: Text(
                      item.name + (isUnlocked ? '' : ' (🔒 Lv.${item.unlockLevel})'),
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      if (isUnlocked) {
                        pet.equipItem(item);
                      } else {
                        final bought = pet.buyCustomizationItem(item);
                        if (!bought) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Reach Level ${item.unlockLevel} or save ${item.cost}🪙 to unlock ${item.name}!'),
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
                    selectedColor: const Color(0xFFA0C7DF).withOpacity(0.2),
                    backgroundColor: AppColors.surfaceLightDark,
                    labelStyle: TextStyle(
                      color: isSelected ? const Color(0xFFA0C7DF) : AppColors.textSecondaryDark,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatureLoreCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('📖', style: TextStyle(fontSize: 16)),
              SizedBox(width: 8),
              Text(
                'Lumi\'s Story',
                style: TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Lumi is an enchanted Furling born from concentrated starlight. With fluffy pastel fur, big sparkling eyes, and tiny feathered wings, Lumi feeds on human presence and mindful focus. Rapid vertical scrolling drains Lumi\'s crystal antennae, while breaks and deep focus restore its radiant glow.',
            style: TextStyle(
              color: AppColors.textSecondaryDark,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
