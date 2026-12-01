import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utilities/time_formatter.dart';
import '../../services/reelpet_bridge_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bridge = context.watch<ReelPetBridgeService>();

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Statistics & Reports'),
        backgroundColor: AppColors.surfaceDark,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryLight,
          labelColor: AppColors.primaryLight,
          unselectedLabelColor: AppColors.textMutedDark,
          tabs: const [
            Tab(text: '7-Day Trend'),
            Tab(text: 'App Breakdown'),
            Tab(text: 'Sessions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _build7DayTrendTab(context, bridge),
          _buildAppBreakdownTab(context, bridge),
          _buildSessionHistoryTab(context, bridge),
        ],
      ),
    );
  }

  // --- TAB 1: 7-DAY TREND ---
  Widget _build7DayTrendTab(BuildContext context, ReelPetBridgeService bridge) {
    final history = bridge.dailyHistory;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSummaryOverviewCard(context, bridge),
          const SizedBox(height: 16),

          // Bar Chart Card
          Container(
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
                  'Daily Reels Watched (Last 7 Days)',
                  style: TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Actual tracked short-form video events recorded locally',
                  style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 200,
                  child: history.isEmpty
                      ? const Center(
                          child: Text(
                            'No recorded days yet. Watch some reels to view trends!',
                            style: TextStyle(color: AppColors.textMutedDark, fontSize: 13),
                          ),
                        )
                      : _buildBarChart(history),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Daily Details List
          const Text(
            'Daily Log Breakdown',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          if (history.isEmpty)
            const Text(
              'No history recorded yet.',
              style: TextStyle(color: AppColors.textMutedDark),
            )
          else
            ...history.map((day) => _buildDayHistoryTile(day)),
        ],
      ),
    );
  }

  Widget _buildBarChart(List<Map<String, dynamic>> history) {
    final maxVal = history.fold<int>(
      10,
      (max, day) {
        final total = (day['totalReels'] as num?)?.toInt() ?? 0;
        return total > max ? total : max;
      },
    );

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (maxVal * 1.25).ceilToDouble(),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final day = history[group.x.toInt()];
              return BarTooltipItem(
                '${day['displayLabel']}\n${rod.toY.toInt()} reels',
                const TextStyle(color: const Color(0xFFB9E5FF), fontWeight: FontWeight.bold),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= history.length) return const SizedBox.shrink();
                final label = history[idx]['displayLabel']?.toString().split(',').first ?? '';
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    label,
                    style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: history.asMap().entries.map((entry) {
          final idx = entry.key;
          final day = entry.value;
          final count = (day['totalReels'] as num?)?.toDouble() ?? 0.0;
          final isToday = idx == history.length - 1;

          return BarChartGroupData(
            x: idx,
            barRods: [
              BarChartRodData(
                toY: count,
                color: isToday ? AppColors.primaryLight : const Color(0xFF52677B),
                width: 18,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryOverviewCard(BuildContext context, ReelPetBridgeService bridge) {
    final confirmed = bridge.summary.confirmedCount;
    final probable = bridge.summary.probableCount;
    final total = bridge.summary.totalTrackedReels;
    final durationSec = bridge.summary.totalMonitoredSeconds > 0
        ? bridge.summary.totalMonitoredSeconds
        : total * 30;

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
            'Today\'s Consumption Summary',
            style: TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  label: 'Total Reels',
                  value: '$total',
                  sub: 'swipes',
                  color: AppColors.primaryLight,
                ),
              ),
              Expanded(
                child: _buildMetricTile(
                  label: 'Watch Time',
                  value: TimeFormatter.formatDuration(durationSec),
                  sub: 'duration',
                  color: const Color(0xFF81A1B7),
                ),
              ),
              Expanded(
                child: _buildMetricTile(
                  label: 'Confirmed',
                  value: '$confirmed',
                  sub: 'prob: $probable',
                  color: AppColors.confirmed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required String sub,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMutedDark, fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(sub, style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10)),
      ],
    );
  }

  Widget _buildDayHistoryTile(Map<String, dynamic> day) {
    final label = day['displayLabel']?.toString() ?? '';
    final count = (day['totalReels'] as num?)?.toInt() ?? 0;
    final sec = (day['estimatedSeconds'] as num?)?.toInt() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Text('📅', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                '$count reels',
                style: const TextStyle(
                  color: AppColors.primaryLight,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${TimeFormatter.formatDuration(sec)})',
                style: const TextStyle(color: AppColors.textMutedDark, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- TAB 2: APP BREAKDOWN ---
  Widget _buildAppBreakdownTab(BuildContext context, ReelPetBridgeService bridge) {
    final breakdown = bridge.appBreakdown;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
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
                  'Per-Platform Usage Share',
                  style: TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tracks reels and estimated duration across target apps',
                  style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
                ),
                const SizedBox(height: 16),

                if (breakdown.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No app events recorded yet today.',
                        style: TextStyle(color: AppColors.textMutedDark),
                      ),
                    ),
                  )
                else
                  ...breakdown.map((item) => _buildAppBreakdownTile(item)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBreakdownTile(Map<String, dynamic> item) {
    final pkg = item['packageName']?.toString() ?? '';
    final name = item['appName']?.toString() ?? pkg;
    final total = (item['totalReels'] as num?)?.toInt() ?? 0;
    final confirmed = (item['confirmed'] as num?)?.toInt() ?? 0;
    final probable = (item['probable'] as num?)?.toInt() ?? 0;
    final rejected = (item['rejected'] as num?)?.toInt() ?? 0;
    final sec = (item['estimatedSeconds'] as num?)?.toInt() ?? (total * 30);

    Color appColor = const Color(0xFF94B8D0);
    IconData appIcon = Icons.movie_outlined;

    if (pkg.contains('instagram')) {
      appColor = const Color(0xFF475B6E);
      appIcon = Icons.camera_alt_outlined;
    } else if (pkg.contains('youtube')) {
      appColor = const Color(0xFF2D3C4C);
      appIcon = Icons.play_arrow_outlined;
    } else if (pkg.contains('musically') || pkg.contains('tiktok')) {
      appColor = const Color(0xFF92B6CD);
      appIcon = Icons.music_note_outlined;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLightDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: appColor.withOpacity(0.15),
                    child: Icon(appIcon, size: 16, color: appColor),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Text(
                '$total reels',
                style: TextStyle(
                  color: appColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Watch Time: ${TimeFormatter.formatDuration(sec)}',
                style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
              ),
              Text(
                'Confirmed: $confirmed  |  Probable: $probable  |  Filtered: $rejected',
                style: const TextStyle(color: AppColors.textMutedDark, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- TAB 3: SESSION HISTORY ---
  Widget _buildSessionHistoryTab(BuildContext context, ReelPetBridgeService bridge) {
    final sessions = bridge.sessionHistory;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Viewing Sessions',
                style: TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${sessions.length} sessions',
                style: const TextStyle(color: AppColors.textMutedDark, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (sessions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No sessions recorded yet.\nReelPet automatically records sessions when you scroll.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMutedDark, height: 1.4),
                ),
              ),
            )
          else
            ...sessions.map((sess) => _buildSessionTile(sess)),
        ],
      ),
    );
  }

  Widget _buildSessionTile(Map<String, dynamic> sess) {
    final pkg = sess['packageName']?.toString() ?? '';
    final app = sess['appName']?.toString() ?? pkg;
    final total = (sess['totalReels'] as num?)?.toInt() ?? 0;
    final durSec = (sess['durationSeconds'] as num?)?.toInt() ?? 0;
    final startTs = (sess['startTime'] as num?)?.toInt() ?? 0;
    final date = DateTime.fromMillisecondsSinceEpoch(startTs);
    final timeStr = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLightDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('🎬', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app,
                    style: const TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Started at $timeStr • Duration: ${TimeFormatter.formatDuration(durSec)}',
                    style: const TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$total reels',
              style: const TextStyle(
                color: AppColors.primaryLight,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
