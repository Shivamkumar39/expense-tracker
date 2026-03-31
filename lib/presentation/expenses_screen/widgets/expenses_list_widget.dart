import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../expenses_screen.dart';
import './expense_item_widget.dart';

class ExpensesListWidget extends StatefulWidget {
  final List<ExpenseModel> expenses;
  final bool isTablet;
  final String currencySymbol;
  final String currencyCode;
  final ValueChanged<String> onDelete;

  const ExpensesListWidget({
    super.key,
    required this.expenses,
    required this.isTablet,
    required this.currencySymbol,
    required this.currencyCode,
    required this.onDelete,
  });

  @override
  State<ExpensesListWidget> createState() => _ExpensesListWidgetState();
}

class _ExpensesListWidgetState extends State<ExpensesListWidget> {
  Map<String, List<ExpenseModel>> _groupByDate(List<ExpenseModel> expenses) {
    final Map<String, List<ExpenseModel>> groups = {};
    final now = DateTime.now();
    for (final e in expenses) {
      String key;
      if (e.date.year == now.year &&
          e.date.month == now.month &&
          e.date.day == now.day) {
        key = 'Today';
      } else if (e.date.year == now.year &&
          e.date.month == now.month &&
          e.date.day == now.day - 1) {
        key = 'Yesterday';
      } else {
        key = '${_monthName(e.date.month)} ${e.date.day}, ${e.date.year}';
      }
      groups.putIfAbsent(key, () => []).add(e);
    }
    return groups;
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByDate(widget.expenses);
    final keys = grouped.keys.toList();

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final key = keys[index];
        final items = grouped[key]!;
        final dayTotal = items.fold(
          0.0,
          (s, e) => s + e.displayAmount(widget.currencyCode),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (index > 0) const SizedBox(height: 16),
            _DateSectionHeader(
              label: key,
              total: dayTotal,
              currencySymbol: widget.currencySymbol,
            ),
            const SizedBox(height: 8),
            if (widget.isTablet)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 3.2,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => ExpenseItemWidget(
                  expense: items[i],
                  animationDelay: i * 50,
                  currencySymbol: widget.currencySymbol,
                  currencyCode: widget.currencyCode,
                  onDelete: widget.onDelete,
                ),
              )
            else
              ...items.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ExpenseItemWidget(
                    expense: entry.value,
                    animationDelay: entry.key * 60,
                    currencySymbol: widget.currencySymbol,
                    currencyCode: widget.currencyCode,
                    onDelete: widget.onDelete,
                  ),
                ),
              ),
          ],
        );
      }, childCount: keys.length),
    );
  }
}

class _DateSectionHeader extends StatelessWidget {
  final String label;
  final double total;
  final String currencySymbol;

  const _DateSectionHeader({
    required this.label,
    required this.total,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.muted,
            letterSpacing: 0.3,
          ),
        ),
        Text(
          '${currencySymbol}${total.toStringAsFixed(2)}',
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.primary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
