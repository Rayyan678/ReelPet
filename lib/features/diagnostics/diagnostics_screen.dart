import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utilities/time_formatter.dart';
import '../../models/reel_event_model.dart';
import '../../services/reelpet_bridge_service.dart';

class DiagnosticsScreen extends StatefulWidget {
  const DiagnosticsScreen({super.key});

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> {
  String _selectedFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final bridge = context.watch<ReelPetBridgeService>();
    final summary = bridge.summary;
    final events = bridge.recentEvents;

    final filteredEvents = _selectedFilter == 'ALL'
        ? events
        : events.where((e) => e.detectionStatus == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Diagnostics & Log'),
        actions: [
          IconButton(
            icon: const Icon(Icons.science_rounded),
            tooltip: 'Inject Simulated Test Event',
            onPressed: () => _showSimulateDialog(context, bridge),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => bridge.fetchRecentEvents(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Diagnostic summary counters
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: AppColors.surfaceDark,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDiagnosticStat('Total Events', '${events.length}', AppColors.textPrimaryDark),
                _buildDiagnosticStat('Confirmed', '${summary.confirmedCount}', AppColors.success),
                _buildDiagnosticStat('Probable', '${summary.probableCount}', AppColors.warning),
                _buildDiagnosticStat('Rejected', '${summary.rejectedCount}', AppColors.danger),
              ],
            ),
          ),

          // Status Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['ALL', 'CONFIRMED', 'PROBABLE', 'UNCLASSIFIED', 'REJECTED'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    onSelected: (val) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Event History List
          Expanded(
            child: filteredEvents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.history_rounded, size: 48, color: AppColors.textMutedDark),
                        const SizedBox(height: 12),
                        Text(
                          'No events recorded yet.',
                          style: AppTypography.bodyMedium(color: AppColors.textSecondaryDark),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Open Instagram, YouTube Shorts, or TikTok with monitoring enabled.',
                          style: AppTypography.caption(color: AppColors.textMutedDark),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredEvents.length,
                    itemBuilder: (context, index) {
                      final item = filteredEvents[index];
                      return _buildEventItemCard(item);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosticStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: AppTypography.headingLarge(color: color)),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.caption(color: AppColors.textSecondaryDark)),
      ],
    );
  }

  Widget _buildEventItemCard(ReelEventModel event) {
    final statusColor = _getStatusColor(event.detectionStatus);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                event.appName.isNotEmpty ? event.appName : event.packageName,
                style: AppTypography.bodyMedium(color: AppColors.textPrimaryDark, weight: FontWeight.w700),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor, width: 1),
                ),
                child: Text(
                  event.detectionStatus,
                  style: AppTypography.badge(color: statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Confidence: ${event.confidence} | Adapter: ${event.detectionAdapter}',
                style: AppTypography.caption(color: AppColors.textSecondaryDark),
              ),
              Text(
                TimeFormatter.formatTimeOnly(event.timestamp),
                style: AppTypography.caption(color: AppColors.textMutedDark),
              ),
            ],
          ),
          if (event.contentSignature.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Signature: ${event.contentSignature}',
              style: AppTypography.caption(color: AppColors.textMutedDark),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (event.rejectionReason != null && event.rejectionReason!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Reason: ${event.rejectionReason}',
              style: AppTypography.caption(color: AppColors.danger),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'CONFIRMED':
        return AppColors.success;
      case 'PROBABLE':
        return AppColors.warning;
      case 'UNCLASSIFIED':
        return AppColors.info;
      case 'REJECTED':
      default:
        return AppColors.danger;
    }
  }

  void _showSimulateDialog(BuildContext context, ReelPetBridgeService bridge) {
    String selectedPkg = 'com.instagram.android';
    String selectedStatus = 'CONFIRMED';
    String selectedConf = 'HIGH';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surfaceDark,
              title: const Text('Inject Simulated Test Event'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedPkg,
                    decoration: const InputDecoration(labelText: 'Platform'),
                    items: const [
                      DropdownMenuItem(value: 'com.instagram.android', child: Text('Instagram Reels')),
                      DropdownMenuItem(value: 'com.google.android.youtube', child: Text('YouTube Shorts')),
                      DropdownMenuItem(value: 'com.zhiliaoapp.musically', child: Text('TikTok Feed')),
                    ],
                    onChanged: (val) => setDialogState(() => selectedPkg = val!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: 'CONFIRMED', child: Text('CONFIRMED (Corroborated)')),
                      DropdownMenuItem(value: 'PROBABLE', child: Text('PROBABLE (Single signal)')),
                      DropdownMenuItem(value: 'REJECTED', child: Text('REJECTED (Debounced/Out of View)')),
                    ],
                    onChanged: (val) {
                      setDialogState(() {
                        selectedStatus = val!;
                        selectedConf = (val == 'CONFIRMED') ? 'HIGH' : (val == 'PROBABLE' ? 'MEDIUM' : 'ZERO');
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final appName = selectedPkg == 'com.instagram.android'
                        ? 'Instagram Reels'
                        : (selectedPkg == 'com.google.android.youtube' ? 'YouTube Shorts' : 'TikTok');

                    final adapter = selectedPkg == 'com.instagram.android'
                        ? 'InstagramAdapter'
                        : (selectedPkg == 'com.google.android.youtube' ? 'YouTubeAdapter' : 'TikTokAdapter');

                    await bridge.injectSimulatedEvent(
                      packageName: selectedPkg,
                      appName: appName,
                      status: selectedStatus,
                      confidence: selectedConf,
                      adapter: adapter,
                      sessionId: 'sim_sess_${DateTime.now().millisecondsSinceEpoch}',
                    );
                  },
                  child: const Text('Inject Event'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

