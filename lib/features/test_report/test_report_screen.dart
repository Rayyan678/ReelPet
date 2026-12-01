import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utilities/time_formatter.dart';
import '../../services/reelpet_bridge_service.dart';

class TestReportScreen extends StatefulWidget {
  const TestReportScreen({super.key});

  @override
  State<TestReportScreen> createState() => _TestReportScreenState();
}

class _TestReportScreenState extends State<TestReportScreen> {
  final TextEditingController _manualCountController = TextEditingController();
  final TextEditingController _sessionIdController = TextEditingController();
  String _selectedPackage = 'com.instagram.android';

  @override
  void initState() {
    super.initState();
    _sessionIdController.text = 'session_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  void dispose() {
    _manualCountController.dispose();
    _sessionIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bridge = context.watch<ReelPetBridgeService>();
    final reports = bridge.groundTruthReports;

    // Aggregate metrics across all ground truth sessions
    int totalManual = 0;
    int totalConfirmed = 0;
    int totalFalsePositives = 0;
    int totalMissed = 0;

    for (var r in reports) {
      totalManual += r.manualCount;
      totalConfirmed += r.confirmedCount;
      totalFalsePositives += r.falsePositives;
      totalMissed += r.missedDetections;
    }

    final double avgPrecision = (totalConfirmed > 0)
        ? ((totalConfirmed - totalFalsePositives).clamp(0, totalConfirmed) / totalConfirmed) * 100.0
        : 0.0;
    final double avgRecall = (totalManual > 0)
        ? ((totalManual - totalMissed).clamp(0, totalManual) / totalManual) * 100.0
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ground-Truth & Accuracy Evaluation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Export CSV',
            onPressed: () => _exportCsv(context, bridge),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete Local Records',
            onPressed: () => _confirmClearData(context, bridge),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAccuracyOverviewCard(
              totalManual: totalManual,
              totalConfirmed: totalConfirmed,
              falsePositives: totalFalsePositives,
              missed: totalMissed,
              precision: avgPrecision,
              recall: avgRecall,
            ),
            const SizedBox(height: 20),
            _buildGroundTruthInputCard(context, bridge),
            const SizedBox(height: 24),
            Text(
              'Recorded Test Sessions',
              style: AppTypography.headingMedium(color: AppColors.textPrimaryDark),
            ),
            const SizedBox(height: 12),
            if (reports.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderDark),
                ),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.science_outlined, size: 40, color: AppColors.textMutedDark),
                      const SizedBox(height: 10),
                      Text(
                        'No ground-truth evaluations logged yet.',
                        style: AppTypography.bodyMedium(color: AppColors.textSecondaryDark),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Watch a set number of reels, then enter your count above to measure precision and recall.',
                        style: AppTypography.caption(color: AppColors.textMutedDark),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final report = reports[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderDark),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatPkg(report.packageName),
                              style: AppTypography.bodyLarge(color: AppColors.textPrimaryDark, weight: FontWeight.w700),
                            ),
                            Text(
                              TimeFormatter.formatTimeOnly(report.timestamp),
                              style: AppTypography.caption(color: AppColors.textMutedDark),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Session: ${report.sessionId}',
                          style: AppTypography.caption(color: AppColors.textSecondaryDark),
                        ),
                        const Divider(color: AppColors.borderDark, height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildSessionStat('Manual Count', '${report.manualCount}', AppColors.accent),
                            _buildSessionStat('Confirmed', '${report.confirmedCount}', AppColors.success),
                            _buildSessionStat('False Pos.', '${report.falsePositives}', AppColors.danger),
                            _buildSessionStat('Missed', '${report.missedDetections}', AppColors.warning),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Text(
                              'Precision: ${report.precision.toStringAsFixed(1)}%',
                              style: AppTypography.caption(
                                color: report.precision >= 80 ? AppColors.success : AppColors.warning,
                                weight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Recall: ${report.recall.toStringAsFixed(1)}%',
                              style: AppTypography.caption(
                                color: report.recall >= 80 ? AppColors.success : AppColors.warning,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAccuracyOverviewCard({
    required int totalManual,
    required int totalConfirmed,
    required int falsePositives,
    required int missed,
    required double precision,
    required double recall,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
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
              Text(
                'Phase 0 Feasibility Metrics',
                style: AppTypography.headingMedium(color: AppColors.textPrimaryDark),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('ACTUAL DB VALUES', style: AppTypography.badge(color: AppColors.primaryLight)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile('Precision', '${precision.toStringAsFixed(1)}%', 'TP / Detected', AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile('Recall', '${recall.toStringAsFixed(1)}%', 'TP / Observed', AppColors.success),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile('False Positives', '$falsePositives', 'Over-counts', AppColors.danger),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile('Missed Reels', '$missed', 'Under-counts', AppColors.warning),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String title, String value, String desc, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTypography.headingLarge(color: color)),
          const SizedBox(height: 2),
          Text(title, style: AppTypography.bodyMedium(color: AppColors.textPrimaryDark, weight: FontWeight.w600)),
          Text(desc, style: AppTypography.caption(color: AppColors.textMutedDark)),
        ],
      ),
    );
  }

  Widget _buildGroundTruthInputCard(BuildContext context, ReelPetBridgeService bridge) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Record Manual Ground-Truth Entry',
            style: AppTypography.headingMedium(color: AppColors.textPrimaryDark),
          ),
          const SizedBox(height: 6),
          Text(
            'Count observed reels manually during a test session, then compare against automatic detection.',
            style: AppTypography.caption(color: AppColors.textSecondaryDark),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedPackage,
            decoration: const InputDecoration(labelText: 'Monitored Platform'),
            items: const [
              DropdownMenuItem(value: 'com.instagram.android', child: Text('Instagram Reels')),
              DropdownMenuItem(value: 'com.google.android.youtube', child: Text('YouTube Shorts')),
              DropdownMenuItem(value: 'com.zhiliaoapp.musically', child: Text('TikTok Feed')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedPackage = val);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sessionIdController,
            decoration: const InputDecoration(labelText: 'Test Session ID'),
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _manualCountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Manually Counted Reels (Integer)'),
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: const Color(0xFFB9E5FF),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.check_circle_rounded),
              label: const Text('Evaluate Session Accuracy', style: TextStyle(fontWeight: FontWeight.w700)),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final manual = int.tryParse(_manualCountController.text.trim());
                if (manual == null) {
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Please enter a valid integer for manual count.')),
                  );
                  return;
                }
                final sessId = _sessionIdController.text.trim();
                final res = await bridge.recordGroundTruth(
                  sessionId: sessId,
                  packageName: _selectedPackage,
                  manualCount: manual,
                );

                if (res != null && mounted) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Evaluated! Precision: ${res.precision.toStringAsFixed(1)}%, Recall: ${res.recall.toStringAsFixed(1)}%'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  // Refresh session ID for next run
                  setState(() {
                    _sessionIdController.text = 'session_${DateTime.now().millisecondsSinceEpoch}';
                    _manualCountController.clear();
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: AppTypography.bodyLarge(color: color, weight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.caption(color: AppColors.textMutedDark)),
      ],
    );
  }

  String _formatPkg(String pkg) {
    switch (pkg) {
      case 'com.instagram.android':
        return 'Instagram Reels';
      case 'com.google.android.youtube':
        return 'YouTube Shorts';
      case 'com.zhiliaoapp.musically':
        return 'TikTok';
      default:
        return pkg.split('.').last;
    }
  }

  void _exportCsv(BuildContext context, ReelPetBridgeService bridge) async {
    final csv = await bridge.exportEventsCsv();
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceDark,
          title: const Text('Diagnostic Metadata CSV Export'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: SingleChildScrollView(
              child: SelectableText(
                csv.isNotEmpty ? csv : 'No event records stored.',
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: csv));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('CSV copied to clipboard!')),
                );
              },
              child: const Text('Copy to Clipboard'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _confirmClearData(BuildContext context, ReelPetBridgeService bridge) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceDark,
          title: const Text('Delete All Local Records?'),
          content: const Text(
            'This will permanently delete all stored accessibility event records and ground-truth evaluations from the local SQLite database. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () async {
                Navigator.pop(ctx);
                await bridge.clearAllData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All local records cleared.')),
                  );
                }
              },
              child: const Text('Delete All'),
            ),
          ],
        );
      },
    );
  }
}
