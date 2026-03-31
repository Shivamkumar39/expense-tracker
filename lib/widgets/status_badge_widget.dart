import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

enum BadgeType { success, warning, error, info, neutral }

class StatusBadgeWidget extends StatelessWidget {
  final String label;
  final BadgeType type;
  final Color? customColor;

  const StatusBadgeWidget({
    super.key,
    required this.label,
    this.type = BadgeType.neutral,
    this.customColor,
  });

  Color _bgColor() {
    if (customColor != null) return customColor!.withAlpha(38);
    switch (type) {
      case BadgeType.success:
        return AppTheme.successContainer;
      case BadgeType.warning:
        return AppTheme.warningContainer;
      case BadgeType.error:
        return AppTheme.errorContainer;
      case BadgeType.info:
        return AppTheme.primaryContainer;
      case BadgeType.neutral:
        return AppTheme.surfaceVariant;
    }
  }

  Color _textColor() {
    if (customColor != null) return customColor!;
    switch (type) {
      case BadgeType.success:
        return AppTheme.success;
      case BadgeType.warning:
        return AppTheme.warning;
      case BadgeType.error:
        return AppTheme.errorColor;
      case BadgeType.info:
        return AppTheme.primary;
      case BadgeType.neutral:
        return AppTheme.muted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor(),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _textColor(),
        ),
      ),
    );
  }
}
