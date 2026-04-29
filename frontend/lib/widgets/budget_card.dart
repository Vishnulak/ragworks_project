import 'package:flutter/material.dart';
import '../config/theme_config.dart';

class BudgetCard extends StatelessWidget {
  final double budget;
  final double spent;
  final String currency;

  const BudgetCard({
    Key? key,
    required this.budget,
    required this.spent,
    this.currency = '₹',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final remaining = budget - spent;
    final percentageSpent = (spent / budget * 100).clamp(0, 100);
    final isOverBudget = spent > budget;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ThemeConfig.surfaceColor,
        border: Border.all(color: ThemeConfig.borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Budget',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: ThemeConfig.textSecondary,
                ),
              ),
              Text(
                '$currency${budget.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ThemeConfig.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentageSpent / 100,
              minHeight: 8,
              backgroundColor: ThemeConfig.backgroundColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverBudget ? ThemeConfig.errorColor : ThemeConfig.successColor,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatItem(
                label: 'Spent',
                value: '$currency${spent.toStringAsFixed(0)}',
                color: ThemeConfig.warningColor,
              ),
              _StatItem(
                label: 'Remaining',
                value: '$currency${remaining.abs().toStringAsFixed(0)}',
                color: isOverBudget
                    ? ThemeConfig.errorColor
                    : ThemeConfig.successColor,
              ),
              _StatItem(
                label: 'Used',
                value: '${percentageSpent.toStringAsFixed(1)}%',
                color: ThemeConfig.primaryColor,
              ),
            ],
          ),

          if (isOverBudget) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ThemeConfig.errorColor.withOpacity(0.1),
                border: Border.all(
                  color: ThemeConfig.errorColor.withOpacity(0.3),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: ThemeConfig.errorColor,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Budget exceeded by $currency${(spent - budget).toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: ThemeConfig.errorColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: ThemeConfig.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
