import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class RiskIndicator extends StatelessWidget {
  final int riskScore; // 0-100
  final String? label;
  final bool showLabel;

  const RiskIndicator({
    Key? key,
    required this.riskScore,
    this.label,
    this.showLabel = true,
  }) : super(key: key);

  Color get _riskColor {
    if (riskScore < 30) return AppTheme.success;
    if (riskScore < 60) return AppTheme.warning;
    return AppTheme.error;
  }

  String get _riskLabel {
    if (riskScore < 30) return 'Low Risk';
    if (riskScore < 60) return 'Medium Risk';
    return 'High Risk';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                child: LinearProgressIndicator(
                  value: riskScore / 100,
                  minHeight: 8,
                  backgroundColor: AppTheme.border,
                  valueColor: AlwaysStoppedAnimation<Color>(_riskColor),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Text(
              '$riskScore',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _riskColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        if (showLabel) ...[
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            label ?? _riskLabel,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _riskColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}
