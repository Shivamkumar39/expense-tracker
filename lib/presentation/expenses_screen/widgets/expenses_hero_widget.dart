import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/loading_skeleton_widget.dart';

class ExpensesHeroWidget extends StatelessWidget {
  final double todayTotal;
  final double monthTotal;
  final double monthlyBudget;
  final double dailyLimit;
  final String currencySymbol;
  final VoidCallback onEditLimits;
  final bool isLoading;

  const ExpensesHeroWidget({
    super.key,
    required this.todayTotal,
    required this.monthTotal,
    required this.monthlyBudget,
    required this.dailyLimit,
    required this.currencySymbol,
    required this.onEditLimits,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = monthlyBudget - monthTotal;
    final progress = monthlyBudget > 0 ? (monthTotal / monthlyBudget).clamp(0.0, 1.0) : 0.0;
    final dailyProgress = dailyLimit > 0 ? (todayTotal / dailyLimit).clamp(0.0, 1.0) : 0.0;
    final isOverDaily = dailyLimit > 0 && todayTotal > dailyLimit;
    final isOverBudget = monthlyBudget > 0 && monthTotal > monthlyBudget;
    final hasWarning = isOverDaily || isOverBudget;

    if (isLoading) {
      return const LoadingSkeletonWidget(
        width: double.infinity,
        height: 148,
        borderRadius: 20,
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: hasWarning
              ? [const Color(0xFFC62828), const Color(0xFFE53935)]
              : [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (hasWarning ? AppTheme.errorColor : AppTheme.primary)
                .withAlpha(77),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Spend',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withAlpha(204),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${currencySymbol}${todayTotal.toStringAsFixed(2)}',
                      style: GoogleFonts.manrope(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                onPressed: onEditLimits,
                tooltip: 'Edit limits',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dailyLimit > 0
                    ? 'Daily limit: ${currencySymbol}${dailyLimit.toStringAsFixed(0)}'
                    : 'Daily limit: Feture Coming Soon',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withAlpha(217),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                '${(dailyProgress * 100).toStringAsFixed(0)}% used',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(46),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              children: [
                Icon(
                  hasWarning ? Icons.warning_rounded : Icons.check_circle_rounded,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 5),
                Text(
                  isOverDaily
                      ? 'Daily limit exceeded'
                      : isOverBudget
                          ? 'Over budget'
                          : 'On track',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Monthly: ${currencySymbol}${monthTotal.toStringAsFixed(2)} / ${currencySymbol}${monthlyBudget.toStringAsFixed(0)}',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withAlpha(217),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                isOverBudget
                    ? '${currencySymbol}${(-remaining).toStringAsFixed(2)} over'
                    : '${currencySymbol}${remaining.toStringAsFixed(2)} left',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withAlpha(64),
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverBudget ? Colors.white : Colors.white,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
