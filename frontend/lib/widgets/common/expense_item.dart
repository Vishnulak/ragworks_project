import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class ExpenseItem extends StatelessWidget {
  final String title;
  final String category;
  final String amount;
  final String date;
  final String? status;
  final Color? statusColor;
  final IconData? categoryIcon;
  final VoidCallback? onTap;
  final String? riskLevel;
  final Color? riskColor;

  const ExpenseItem({
    Key? key,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.status,
    this.statusColor,
    this.categoryIcon,
    this.onTap,
    this.riskLevel,
    this.riskColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: [AppTheme.shadowSm],
        ),
        child: Row(
          children: [
            // Category Icon
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Icon(
                categoryIcon ?? Icons.shopping_bag,
                color: AppTheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  Row(
                    children: [
                      Text(
                        category,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: AppTheme.spacingMd),
                      Text(
                        date,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Amount and Status
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amount,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppTheme.spacingSm),
                if (status != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingSm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (statusColor ?? AppTheme.primary).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: Text(
                      status!,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: statusColor ?? AppTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                if (riskLevel != null) ...[
                  const SizedBox(height: AppTheme.spacingSm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingSm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (riskColor ?? AppTheme.warning).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: Text(
                      riskLevel!,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: riskColor ?? AppTheme.warning,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
