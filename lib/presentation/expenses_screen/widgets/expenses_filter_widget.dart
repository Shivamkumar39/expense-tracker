import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../expenses_screen.dart';

class ExpensesFilterWidget extends StatelessWidget {
  final ExpenseFilter activeFilter;
  final ValueChanged<ExpenseFilter> onFilterChanged;

  const ExpensesFilterWidget({
    super.key,
    required this.activeFilter,
    required this.onFilterChanged,
  });

  // @override
  // Widget build(BuildContext context) {
  // return Row(
  //   children: [
  //     _FilterChip(
  //       label: 'Today',
  //       isActive: activeFilter == ExpenseFilter.today,
  //       onTap: () => onFilterChanged(ExpenseFilter.today),
  //     ),
  //     const SizedBox(width: 8),
  //     _FilterChip(
  //       label: 'This Week',
  //       isActive: activeFilter == ExpenseFilter.week,
  //       onTap: () => onFilterChanged(ExpenseFilter.week),
  //     ),
  //     const SizedBox(width: 8),
  //     _FilterChip(
  //       label: 'This Month',
  //       isActive: activeFilter == ExpenseFilter.month,
  //       onTap: () => onFilterChanged(ExpenseFilter.month),
  //     ),
  //   ],
  // );
  //}

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'Today',
            isActive: activeFilter == ExpenseFilter.today,
            onTap: () => onFilterChanged(ExpenseFilter.today),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'This Week',
            isActive: activeFilter == ExpenseFilter.week,
            onTap: () => onFilterChanged(ExpenseFilter.week),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'This Month',
            isActive: activeFilter == ExpenseFilter.month,
            onTap: () => onFilterChanged(ExpenseFilter.month),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primary : AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(100),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppTheme.primary.withAlpha(64),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(100),
          splashColor: Colors.white.withAlpha(51),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : AppTheme.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
