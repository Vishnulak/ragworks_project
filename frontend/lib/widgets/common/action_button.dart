import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

enum ActionButtonType { approve, reject, negotiate, primary, secondary }

class ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final ActionButtonType type;
  final bool isLoading;
  final IconData? icon;
  final bool fullWidth;

  const ActionButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.type = ActionButtonType.primary,
    this.isLoading = false,
    this.icon,
    this.fullWidth = false,
  }) : super(key: key);

  Color get _backgroundColor {
    switch (type) {
      case ActionButtonType.approve:
        return AppTheme.success;
      case ActionButtonType.reject:
        return AppTheme.error;
      case ActionButtonType.negotiate:
        return AppTheme.warning;
      case ActionButtonType.primary:
        return AppTheme.primary;
      case ActionButtonType.secondary:
        return AppTheme.surfaceVariant;
    }
  }

  Color get _foregroundColor {
    if (type == ActionButtonType.secondary) {
      return AppTheme.textPrimary;
    }
    return AppTheme.textInverse;
  }

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: _backgroundColor,
        foregroundColor: _foregroundColor,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMd,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        elevation: 0,
      ),
      child: isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(_foregroundColor),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: AppTheme.spacingSm),
                ],
                Text(label),
              ],
            ),
    );

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
