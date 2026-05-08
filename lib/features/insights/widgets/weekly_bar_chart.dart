import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/insights_provider.dart';
import '../../../app/theme.dart';
import '../../../core/extensions/number_extensions.dart';

class WeekComparisonCard extends ConsumerWidget {
  const WeekComparisonCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(weekComparisonProvider);
    final thisWeek = data['thisWeek'] ?? 0;
    final lastWeek = data['lastWeek'] ?? 0;

    // Calculate difference percentage
    final diff = lastWeek == 0 ? 0.0 : ((thisWeek - lastWeek) / lastWeek * 100);
    final isMore = thisWeek >= lastWeek;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────
          const Text(
            'Weekly comparison',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),

          // Difference badge
          Row(
            children: [
              Icon(
                isMore
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 14,
                color: isMore ? AppColors.expense : AppColors.income,
              ),
              const SizedBox(width: 4),
              Text(
                '${diff.abs().toStringAsFixed(0)}% vs last week',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isMore ? AppColors.expense : AppColors.income,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Bar Chart ────────────────────────────
          SizedBox(
            height: 120,
            child: BarChart(
              BarChartData(
                maxY:
                    [thisWeek, lastWeek, 100].reduce((a, b) => a > b ? a : b) *
                    1.3,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final labels = ['Last week', 'This week'];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            labels[value.toInt()],
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  // Last week bar
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: lastWeek == 0 ? 2 : lastWeek,
                        color: AppColors.textSecondary.withOpacity(0.3),
                        width: 50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                  // This week bar
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: thisWeek == 0 ? 2 : thisWeek,
                        color: isMore
                            ? AppColors.expense.withOpacity(0.8)
                            : AppColors.primary,
                        width: 50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Amount Row ───────────────────────────
          Row(
            children: [
              Expanded(
                child: _AmountBox(
                  label: 'Last week',
                  amount: lastWeek.toCurrency(),
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _AmountBox(
                  label: 'This week',
                  amount: thisWeek.toCurrency(),
                  color: isMore ? AppColors.expense : AppColors.income,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountBox extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;

  const _AmountBox({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
