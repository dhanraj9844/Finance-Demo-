import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/home_provider.dart';
import '../../../app/theme.dart';
import '../../../core/extensions/number_extensions.dart';

class BalanceCard extends ConsumerWidget {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider);
    final income  = ref.watch(totalIncomeProvider);
    final expense = ref.watch(totalExpenseProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        // Beautiful gradient card
        gradient: const LinearGradient(
          colors: [Color(0xFF1D9E75), Color(0xFF0F6E56)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Total Balance Label ──────────────────
          const Text(
            'Total Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),

          // ── Balance Amount ───────────────────────
          Text(
            balance.toCurrency(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 24),

          // ── Income and Expense Row ───────────────
          Row(
            children: [
              // Income
              Expanded(
                child: _StatItem(
                  label: 'Income',
                  amount: income.toCurrency(),
                  icon: Icons.arrow_downward_rounded,
                  iconColor: const Color(0xFF9FE1CB),
                ),
              ),
              // Divider
              Container(
                width: 1,
                height: 40,
                color: Colors.white24,
              ),
              // Expense
              Expanded(
                child: _StatItem(
                  label: 'Expenses',
                  amount: expense.toCurrency(),
                  icon: Icons.arrow_upward_rounded,
                  iconColor: const Color(0xFFF09595),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Small stat item inside balance card
class _StatItem extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;
  final Color iconColor;

  const _StatItem({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          // Icon circle
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                ),
              ),
              Text(
                amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}