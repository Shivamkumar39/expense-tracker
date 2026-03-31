// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../../theme/app_theme.dart';

// class ReportsKpiRowWidget extends StatelessWidget {
//   final double totalSpent;
//   final double budget;
//   final double remaining;
//   final double avgDaily;
//   final bool isTablet;

//   const ReportsKpiRowWidget({
//     super.key,
//     required this.totalSpent,
//     required this.budget,
//     required this.remaining,
//     required this.avgDaily,
//     required this.isTablet,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isOverBudget = remaining < 0;

//     final kpis = [
//       _KpiData(
//         label: 'Total Spent',
//         value: '\$${totalSpent.toStringAsFixed(2)}',
//         icon: Icons.account_balance_wallet_rounded,
//         color: AppTheme.primary,
//         bgColor: AppTheme.primaryContainer,
//       ),
//       _KpiData(
//         label: 'Monthly Budget',
//         value: '\$${budget.toStringAsFixed(0)}',
//         icon: Icons.pie_chart_rounded,
//         color: AppTheme.catEntertainment,
//         bgColor: AppTheme.catEntertainment.withAlpha(36),
//       ),
//       _KpiData(
//         label: isOverBudget ? 'Over Budget' : 'Remaining',
//         value: '\$${remaining.abs().toStringAsFixed(2)}',
//         icon: isOverBudget ? Icons.warning_rounded : Icons.savings_rounded,
//         color: isOverBudget ? AppTheme.errorColor : AppTheme.success,
//         bgColor: isOverBudget
//             ? AppTheme.errorContainer
//             : AppTheme.successContainer,
//         isAlert: isOverBudget,
//       ),
//       _KpiData(
//         label: 'Avg / Day',
//         value: '\$${avgDaily.toStringAsFixed(2)}',
//         icon: Icons.trending_up_rounded,
//         color: AppTheme.warning,
//         bgColor: AppTheme.warningContainer,
//       ),
//     ];

//     return GridView.count(
//       crossAxisCount: 2,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       crossAxisSpacing: 12,
//       mainAxisSpacing: 12,
//       childAspectRatio: isTablet ? 2.2 : 1.85,
//       children: kpis.map((kpi) => _KpiCard(data: kpi)).toList(),
//     );
//   }
// }

// class _KpiData {
//   final String label;
//   final String value;
//   final IconData icon;
//   final Color color;
//   final Color bgColor;
//   final bool isAlert;

//   _KpiData({
//     required this.label,
//     required this.value,
//     required this.icon,
//     required this.color,
//     required this.bgColor,
//     this.isAlert = false,
//   });
// }

// class _KpiCard extends StatelessWidget {
//   final _KpiData data;

//   const _KpiCard({required this.data});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: AppTheme.surface,
//         borderRadius: BorderRadius.circular(16),
//         border: data.isAlert
//             ? Border.all(color: AppTheme.errorColor.withAlpha(77), width: 1.5)
//             : Border.all(color: const Color(0xFFEEF2F6), width: 1),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withAlpha(10),
//             blurRadius: 10,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Container(
//                 width: 34,
//                 height: 34,
//                 decoration: BoxDecoration(
//                   color: data.bgColor,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(data.icon, color: data.color, size: 18),
//               ),
//               if (data.isAlert)
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 7,
//                     vertical: 3,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppTheme.errorContainer,
//                     borderRadius: BorderRadius.circular(100),
//                   ),
//                   child: Text(
//                     '!',
//                     style: GoogleFonts.manrope(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w800,
//                       color: AppTheme.errorColor,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 data.value,
//                 style: GoogleFonts.manrope(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w800,
//                   color: data.isAlert
//                       ? AppTheme.errorColor
//                       : const Color(0xFF1A2332),
//                   fontFeatures: const [FontFeature.tabularFigures()],
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 data.label,
//                 style: GoogleFonts.manrope(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w500,
//                   color: AppTheme.muted,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class ReportsKpiRowWidget extends StatelessWidget {
  final double totalSpent;
  final double budget;
  final double remaining;
  final double avgDaily;
  final bool isTablet;
  final String currencySymbol;

  const ReportsKpiRowWidget({
    super.key,
    required this.totalSpent,
    required this.budget,
    required this.remaining,
    required this.avgDaily,
    required this.isTablet,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final isOverBudget = remaining < 0;

    final kpis = [
      _KpiData(
        label: 'Total Spent',
        value: '$currencySymbol${totalSpent.toStringAsFixed(2)}',
        icon: Icons.account_balance_wallet_rounded,
        color: AppTheme.primary,
        bgColor: AppTheme.primaryContainer,
      ),
      _KpiData(
        label: 'Monthly Budget',
        value: '$currencySymbol${budget.toStringAsFixed(0)}',
        icon: Icons.pie_chart_rounded,
        color: AppTheme.catEntertainment,
        bgColor: AppTheme.catEntertainment.withAlpha(36),
      ),
      _KpiData(
        label: isOverBudget ? 'Over Budget' : 'Remaining',
        value: '$currencySymbol${remaining.abs().toStringAsFixed(2)}',
        icon: isOverBudget ? Icons.warning_rounded : Icons.savings_rounded,
        color: isOverBudget ? AppTheme.errorColor : AppTheme.success,
        bgColor: isOverBudget
            ? AppTheme.errorContainer
            : AppTheme.successContainer,
        isAlert: isOverBudget,
      ),
      _KpiData(
        label: 'Avg / Day',
        value: '$currencySymbol${avgDaily.toStringAsFixed(2)}',
        icon: Icons.trending_up_rounded,
        color: AppTheme.warning,
        bgColor: AppTheme.warningContainer,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: kpis.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: isTablet ? 118 : 126,
      ),
      itemBuilder: (_, index) => _KpiCard(data: kpis[index]),
    );
  }
}

class _KpiData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final bool isAlert;

  _KpiData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
    this.isAlert = false,
  });
}

class _KpiCard extends StatelessWidget {
  final _KpiData data;

  const _KpiCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: data.isAlert
            ? Border.all(color: AppTheme.errorColor.withAlpha(77), width: 1.5)
            : Border.all(color: const Color(0xFFEEF2F6), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: data.bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(data.icon, color: data.color, size: 18),
              ),
              if (data.isAlert)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.errorContainer,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    '!',
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.errorColor,
                    ),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: data.isAlert
                      ? AppTheme.errorColor
                      : const Color(0xFF1A2332),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
