import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../config/theme_config.dart';
import 'risk_indicator.dart';

class ExpenseCard extends StatelessWidget {
  final Expense expense;

  const ExpenseCard({
    Key? key,
    required this.expense,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.description,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ThemeConfig.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      expense.type,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: ThemeConfig.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              RiskIndicator(riskScore: expense.riskScore.toInt()),
            ],
          ),
          const SizedBox(height: 12),

          // Amount and Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${expense.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ThemeConfig.primaryColor,
                ),
              ),
              _buildStatusBadge(),
            ],
          ),
          const SizedBox(height: 12),

          // Details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                expense.status.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: ThemeConfig.textSecondary,
                ),
              ),
              Text(
                _formatDate(expense.createdAt),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: ThemeConfig.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    String dec = expense.decision ?? 'PENDING';

    switch (dec) {
      case 'APPROVE':
        backgroundColor = ThemeConfig.successColor.withOpacity(0.1);
        textColor = ThemeConfig.successColor;
        icon = Icons.check_circle;
        break;
      case 'REJECT':
        backgroundColor = ThemeConfig.errorColor.withOpacity(0.1);
        textColor = ThemeConfig.errorColor;
        icon = Icons.cancel;
        break;
      case 'NEGOTIATE':
        backgroundColor = ThemeConfig.warningColor.withOpacity(0.1);
        textColor = ThemeConfig.warningColor;
        icon = Icons.chat_bubble;
        break;
      default:
        backgroundColor = ThemeConfig.infoColor.withOpacity(0.1);
        textColor = ThemeConfig.infoColor;
        icon = Icons.schedule;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            dec,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}
