// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../../theme/app_theme.dart';
// import '../report_screen.dart';

// class ReportsPieChartWidget extends StatefulWidget {
//   final List<CategorySpend> categoryData;
//   final double totalSpent;

//   const ReportsPieChartWidget({
//     super.key,
//     required this.categoryData,
//     required this.totalSpent,
//   });

//   @override
//   State<ReportsPieChartWidget> createState() => _ReportsPieChartWidgetState();
// }

// class _ReportsPieChartWidgetState extends State<ReportsPieChartWidget>
//     with SingleTickerProviderStateMixin {
//   // TODO: Replace with Riverpod/Bloc for production
//   int _touchedIndex = -1;
//   late AnimationController _animController;
//   late Animation<double> _animation;

//   @override
//   void initState() {
//     super.initState();
//     _animController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     );
//     _animation = CurvedAnimation(
//       parent: _animController,
//       curve: Curves.easeOutCubic,
//     );
//     _animController.forward();
//   }

//   @override
//   void dispose() {
//     _animController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final sorted = List<CategorySpend>.from(widget.categoryData)
//       ..sort((a, b) => b.amount.compareTo(a.amount));
//     final topCategory = sorted.isNotEmpty ? sorted.first : null;

//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: AppTheme.surface,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withAlpha(13),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Spending by Category',
//             style: GoogleFonts.manrope(
//               fontSize: 15,
//               fontWeight: FontWeight.w700,
//               color: const Color(0xFF1A2332),
//             ),
//           ),
//           Text(
//             'March 2026',
//             style: GoogleFonts.manrope(
//               fontSize: 12,
//               fontWeight: FontWeight.w400,
//               color: AppTheme.muted,
//             ),
//           ),
//           const SizedBox(height: 20),
//           AnimatedBuilder(
//             animation: _animation,
//             builder: (context, _) {
//               return SizedBox(
//                 height: 200,
//                 child: Stack(
//                   alignment: Alignment.center,
//                   children: [
//                     PieChart(
//                       PieChartData(
//                         pieTouchData: PieTouchData(
//                           touchCallback: (event, response) {
//                             // TODO: Replace with Riverpod/Bloc for production
//                             setState(() {
//                               if (response?.touchedSection != null &&
//                                   event is! FlTapUpEvent) {
//                                 _touchedIndex = response!
//                                     .touchedSection!
//                                     .touchedSectionIndex;
//                               } else {
//                                 _touchedIndex = -1;
//                               }
//                             });
//                           },
//                         ),
//                         sections: widget.categoryData.asMap().entries.map((
//                           entry,
//                         ) {
//                           final i = entry.key;
//                           final cat = entry.value;
//                           final isTouched = i == _touchedIndex;
//                           final pct = widget.totalSpent > 0
//                               ? (cat.amount / widget.totalSpent * 100)
//                               : 0.0;
//                           final color =
//                               AppTheme.categoryColors[cat.category] ??
//                               AppTheme.catOther;
//                           return PieChartSectionData(
//                             value: cat.amount * _animation.value,
//                             color: color,
//                             radius: isTouched ? 65 : 55,
//                             showTitle: isTouched,
//                             title: '${pct.toStringAsFixed(0)}%',
//                             titleStyle: GoogleFonts.manrope(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w700,
//                               color: Colors.white,
//                             ),
//                           );
//                         }).toList(),
//                         centerSpaceRadius: 50,
//                         sectionsSpace: 2,
//                       ),
//                     ),
//                     if (topCategory != null && _touchedIndex == -1)
//                       Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Text(
//                             topCategory.category,
//                             style: GoogleFonts.manrope(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                               color: AppTheme.muted,
//                             ),
//                           ),
//                           Text(
//                             '\$${topCategory.amount.toStringAsFixed(0)}',
//                             style: GoogleFonts.manrope(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w800,
//                               color: const Color(0xFF1A2332),
//                               fontFeatures: const [
//                                 FontFeature.tabularFigures(),
//                               ],
//                             ),
//                           ),
//                           Text(
//                             'Top spend',
//                             style: GoogleFonts.manrope(
//                               fontSize: 10,
//                               fontWeight: FontWeight.w400,
//                               color: AppTheme.muted,
//                             ),
//                           ),
//                         ],
//                       ),
//                     if (_touchedIndex != -1 &&
//                         _touchedIndex < widget.categoryData.length)
//                       Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Text(
//                             widget.categoryData[_touchedIndex].category,
//                             style: GoogleFonts.manrope(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                               color: AppTheme.muted,
//                             ),
//                           ),
//                           Text(
//                             '\$${widget.categoryData[_touchedIndex].amount.toStringAsFixed(2)}',
//                             style: GoogleFonts.manrope(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w800,
//                               color: const Color(0xFF1A2332),
//                               fontFeatures: const [
//                                 FontFeature.tabularFigures(),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                   ],
//                 ),
//               );
//             },
//           ),
//           const SizedBox(height: 16),
//           // Legend
//           Wrap(
//             spacing: 12,
//             runSpacing: 8,
//             children: widget.categoryData.map((cat) {
//               final color =
//                   AppTheme.categoryColors[cat.category] ?? AppTheme.catOther;
//               return Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     width: 10,
//                     height: 10,
//                     decoration: BoxDecoration(
//                       color: color,
//                       shape: BoxShape.circle,
//                     ),
//                   ),
//                   const SizedBox(width: 5),
//                   Text(
//                     cat.category,
//                     style: GoogleFonts.manrope(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w500,
//                       color: AppTheme.muted,
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../report_screen.dart';

class ReportsPieChartWidget extends StatefulWidget {
  final String monthLabel;
  final List<CategorySpend> categoryData;
  final double totalSpent;
  final String currencySymbol;

  const ReportsPieChartWidget({
    super.key,
    required this.monthLabel,
    required this.categoryData,
    required this.totalSpent,
    required this.currencySymbol,
  });

  @override
  State<ReportsPieChartWidget> createState() => _ReportsPieChartWidgetState();
}

class _ReportsPieChartWidgetState extends State<ReportsPieChartWidget>
    with SingleTickerProviderStateMixin {
  int _touchedIndex = -1;
  late AnimationController _animController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sorted = List<CategorySpend>.from(widget.categoryData)
      ..sort((a, b) => b.amount.compareTo(a.amount));
    final topCategory = sorted.isNotEmpty ? sorted.first : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: sorted.isEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spending by Category',
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A2332),
                  ),
                ),
                Text(
                  widget.monthLabel,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.muted,
                  ),
                ),
                const SizedBox(height: 28),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.pie_chart_outline_rounded,
                          size: 34,
                          color: AppTheme.muted.withAlpha(140),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No category data for this month',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spending by Category',
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A2332),
                  ),
                ),
                Text(
                  widget.monthLabel,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.muted,
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, _) {
                    return SizedBox(
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          PieChart(
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback: (event, response) {
                                  setState(() {
                                    if (response?.touchedSection != null &&
                                        event is! FlTapUpEvent) {
                                      _touchedIndex = response!
                                          .touchedSection!
                                          .touchedSectionIndex;
                                    } else {
                                      _touchedIndex = -1;
                                    }
                                  });
                                },
                              ),
                              sections: sorted.asMap().entries.map((entry) {
                                final i = entry.key;
                                final cat = entry.value;
                                final isTouched = i == _touchedIndex;
                                final pct = widget.totalSpent > 0
                                    ? (cat.amount / widget.totalSpent * 100)
                                    : 0.0;
                                final color =
                                    AppTheme.categoryColors[cat.category] ??
                                    AppTheme.catOther;
                                return PieChartSectionData(
                                  value: cat.amount * _animation.value,
                                  color: color,
                                  radius: isTouched ? 68 : 58,
                                  showTitle: isTouched,
                                  title: '${pct.toStringAsFixed(0)}%',
                                  titleStyle: GoogleFonts.manrope(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                );
                              }).toList(),
                              centerSpaceRadius: 54,
                              sectionsSpace: 2,
                            ),
                          ),
                          if (topCategory != null && _touchedIndex == -1)
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  topCategory.category,
                                  style: GoogleFonts.manrope(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.muted,
                                  ),
                                ),
                                Text(
                                  '${widget.currencySymbol}${topCategory.amount.toStringAsFixed(0)}',
                                  style: GoogleFonts.manrope(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1A2332),
                                  ),
                                ),
                                Text(
                                  'Top spend',
                                  style: GoogleFonts.manrope(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w400,
                                    color: AppTheme.muted,
                                  ),
                                ),
                              ],
                            ),
                          if (_touchedIndex != -1 && _touchedIndex < sorted.length)
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  sorted[_touchedIndex].category,
                                  style: GoogleFonts.manrope(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.muted,
                                  ),
                                ),
                                Text(
                                  '${widget.currencySymbol}${sorted[_touchedIndex].amount.toStringAsFixed(2)}',
                                  style: GoogleFonts.manrope(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1A2332),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: sorted.map((cat) {
                    final color =
                        AppTheme.categoryColors[cat.category] ??
                        AppTheme.catOther;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          cat.category,
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.muted,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }
}
