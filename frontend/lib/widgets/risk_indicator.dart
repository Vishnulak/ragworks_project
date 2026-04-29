import 'package:flutter/material.dart';
import '../config/theme_config.dart';

class RiskIndicator extends StatelessWidget {
  final int riskScore;
  final double size;

  const RiskIndicator({
    Key? key,
    required this.riskScore,
    this.size = 60,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final riskLevel = _getRiskLevel();
    final color = _getRiskColor();

    return Column(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.1),
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  riskScore.toString(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  'Risk',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          riskLevel,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  String _getRiskLevel() {
    if (riskScore < 25) return 'Low';
    if (riskScore < 50) return 'Medium';
    if (riskScore < 75) return 'High';
    return 'Critical';
  }

  Color _getRiskColor() {
    if (riskScore < 25) return ThemeConfig.successColor;
    if (riskScore < 50) return ThemeConfig.warningColor;
    if (riskScore < 75) return ThemeConfig.errorColor;
    return const Color(0xFF7C3AED);
  }
}
