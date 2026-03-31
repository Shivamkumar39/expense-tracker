// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../../theme/app_theme.dart';
// import '../report_screen.dart';

// class ReportsBarChartWidget extends StatefulWidget {
//   final List<DailySpend> dailyData;
//   final double avgDaily;

//   const ReportsBarChartWidget({
//     super.key,
//     required this.dailyData,
//     required this.avgDaily,
//   });

//   @override
//   State<ReportsBarChartWidget> createState() => _ReportsBarChartWidgetState();
// }

// class _ReportsBarChartWidgetState extends State<ReportsBarChartWidget>
//     with SingleTickerProviderStateMixin {
//   // TODO: Replace with Riverpod/Bloc for production
//   int _touchedIndex = -1;
//   late AnimationController _animController;
//   late Animation<double> _scaleAnim;

//   @override
//   void initState() {
//     super.initState();
//     _animController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 700),
//     );
//     _scaleAnim = CurvedAnimation(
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

//   double get _maxY {
//     final max = widget.dailyData
//         .map((d) => d.amount)
//         .reduce((a, b) => a > b ? a : b);
//     return (max * 1.25).ceilToDouble();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final primary = AppTheme.primary;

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
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Daily Spending',
//                     style: GoogleFonts.manrope(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFF1A2332),
//                     ),
//                   ),
//                   Text(
//                     'March 2026',
//                     style: GoogleFonts.manrope(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w400,
//                       color: AppTheme.muted,
//                     ),
//                   ),
//                 ],
//               ),
//               Row(
//                 children: [
//                   Container(
//                     width: 12,
//                     height: 3,
//                     decoration: BoxDecoration(
//                       color: AppTheme.warning,
//                       borderRadius: BorderRadius.circular(100),
//                     ),
//                   ),
//                   const SizedBox(width: 5),
//                   Text(
//                     'Avg \$${widget.avgDaily.toStringAsFixed(0)}/day',
//                     style: GoogleFonts.manrope(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                       color: AppTheme.warning,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           AnimatedBuilder(
//             animation: _scaleAnim,
//             builder: (context, _) {
//               return SizedBox(
//                 height: 200,
//                 child: BarChart(
//                   BarChartData(
//                     maxY: _maxY,
//                     minY: 0,
//                     barTouchData: BarTouchData(
//                       touchCallback: (event, response) {
//                         // TODO: Replace with Riverpod/Bloc for production
//                         setState(() {
//                           if (response?.spot != null &&
//                               event is! FlTapUpEvent &&
//                               event is! FlPanEndEvent) {
//                             _touchedIndex =
//                                 response!.spot!.touchedBarGroupIndex;
//                           } else {
//                             _touchedIndex = -1;
//                           }
//                         });
//                       },
//                       touchTooltipData: BarTouchTooltipData(
//                         tooltipBgColor: const Color(0xFF1A2332),
//                         tooltipRoundedRadius: 8,
//                         getTooltipItem: (group, _, rod, __) {
//                           final day = widget.dailyData[group.x].day;
//                           return BarTooltipItem(
//                             'Mar $day\n',
//                             GoogleFonts.manrope(
//                               fontSize: 11,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white70,
//                             ),
//                             children: [
//                               TextSpan(
//                                 text: '\$${rod.toY.toStringAsFixed(2)}',
//                                 style: GoogleFonts.manrope(
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w700,
//                                   color: Colors.white,
//                                   fontFeatures: const [
//                                     FontFeature.tabularFigures(),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//                     titlesData: FlTitlesData(
//                       leftTitles: AxisTitles(
//                         sideTitles: SideTitles(
//                           showTitles: true,
//                           reservedSize: 44,
//                           interval: _maxY / 4,
//                           getTitlesWidget: (value, _) => Text(
//                             '\$${value.toInt()}',
//                             style: GoogleFonts.manrope(
//                               fontSize: 10,
//                               fontWeight: FontWeight.w400,
//                               color: AppTheme.muted,
//                               fontFeatures: const [
//                                 FontFeature.tabularFigures(),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                       bottomTitles: AxisTitles(
//                         sideTitles: SideTitles(
//                           showTitles: true,
//                           reservedSize: 22,
//                           interval: 5,
//                           getTitlesWidget: (value, _) {
//                             final idx = value.toInt();
//                             if (idx >= 0 && idx < widget.dailyData.length) {
//                               final day = widget.dailyData[idx].day;
//                               if (day % 5 == 0 || day == 1) {
//                                 return Text(
//                                   '$day',
//                                   style: GoogleFonts.manrope(
//                                     fontSize: 10,
//                                     fontWeight: FontWeight.w400,
//                                     color: AppTheme.muted,
//                                   ),
//                                 );
//                               }
//                             }
//                             return const SizedBox.shrink();
//                           },
//                         ),
//                       ),
//                       rightTitles: const AxisTitles(
//                         sideTitles: SideTitles(showTitles: false),
//                       ),
//                       topTitles: const AxisTitles(
//                         sideTitles: SideTitles(showTitles: false),
//                       ),
//                     ),
//                     gridData: FlGridData(
//                       drawVerticalLine: false,
//                       horizontalInterval: _maxY / 4,
//                       getDrawingHorizontalLine: (_) => FlLine(
//                         color: const Color(0xFFEEF2F6),
//                         strokeWidth: 1,
//                         dashArray: [4, 4],
//                       ),
//                     ),
//                     borderData: FlBorderData(show: false),
//                     barGroups: widget.dailyData.asMap().entries.map((entry) {
//                       final i = entry.key;
//                       final d = entry.value;
//                       final isTouched = i == _touchedIndex;
//                       final isHighSpend = d.amount > widget.avgDaily * 1.5;
//                       return BarChartGroupData(
//                         x: i,
//                         barRods: [
//                           BarChartRodData(
//                             toY: d.amount * _scaleAnim.value,
//                             width: isTouched ? 10 : 7,
//                             borderRadius: const BorderRadius.vertical(
//                               top: Radius.circular(4),
//                             ),
//                             gradient: LinearGradient(
//                               colors: isHighSpend
//                                   ? [
//                                       AppTheme.errorColor.withAlpha(204),
//                                       AppTheme.errorColor,
//                                     ]
//                                   : [primary.withAlpha(179), primary],
//                               begin: Alignment.bottomCenter,
//                               end: Alignment.topCenter,
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//                     extraLinesData: ExtraLinesData(
//                       horizontalLines: [
//                         HorizontalLine(
//                           y: widget.avgDaily,
//                           color: AppTheme.warning,
//                           strokeWidth: 1.5,
//                           dashArray: [6, 4],
//                           label: HorizontalLineLabel(show: false),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//           const SizedBox(height: 8),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               _LegendDot(color: AppTheme.primary, label: 'Normal spend'),
//               const SizedBox(width: 16),
//               _LegendDot(
//                 color: AppTheme.errorColor,
//                 label: 'High spend (>1.5× avg)',
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _LegendDot extends StatelessWidget {
//   final Color color;
//   final String label;

//   const _LegendDot({required this.color, required this.label});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Container(
//           width: 10,
//           height: 10,
//           decoration: BoxDecoration(color: color, shape: BoxShape.circle),
//         ),
//         const SizedBox(width: 5),
//         Text(
//           label,
//           style: GoogleFonts.manrope(
//             fontSize: 11,
//             fontWeight: FontWeight.w400,
//             color: AppTheme.muted,
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../report_screen.dart';

class ReportsBarChartWidget extends StatefulWidget {
  final String monthLabel;
  final List<DailySpend> dailyData;
  final double avgDaily;
  final String currencySymbol;

  const ReportsBarChartWidget({
    super.key,
    required this.monthLabel,
    required this.dailyData,
    required this.avgDaily,
    required this.currencySymbol,
  });

  @override
  State<ReportsBarChartWidget> createState() => _ReportsBarChartWidgetState();
}

class _ReportsBarChartWidgetState extends State<ReportsBarChartWidget>
    with SingleTickerProviderStateMixin {
  int _touchedIndex = -1;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnim = CurvedAnimation(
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

  bool get _hasData => widget.dailyData.any((d) => d.amount > 0);

  double get _maxY {
    if (!_hasData) return 10;
    final max = widget.dailyData
        .map((d) => d.amount)
        .reduce((a, b) => a > b ? a : b);
    return (max * 1.25).ceilToDouble().clamp(10, double.infinity);
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primary;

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
      child: !_hasData
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Spending',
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
                          Icons.bar_chart_rounded,
                          size: 34,
                          color: AppTheme.muted.withAlpha(140),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No daily spending data for this month',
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Spending',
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
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 3,
                          decoration: BoxDecoration(
                            color: AppTheme.warning,
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Avg ${widget.currencySymbol}${widget.avgDaily.toStringAsFixed(0)}/day',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.warning,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _scaleAnim,
                  builder: (context, _) {
                    return SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          maxY: _maxY,
                          minY: 0,
                          barTouchData: BarTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                if (response?.spot != null &&
                                    event is! FlTapUpEvent &&
                                    event is! FlPanEndEvent) {
                                  _touchedIndex =
                                      response!.spot!.touchedBarGroupIndex;
                                } else {
                                  _touchedIndex = -1;
                                }
                              });
                            },
                            touchTooltipData: BarTouchTooltipData(
                              tooltipBgColor: const Color(0xFF1A2332),
                              tooltipRoundedRadius: 8,
                              getTooltipItem: (group, _, rod, __) {
                                final day = widget.dailyData[group.x].day;
                                return BarTooltipItem(
                                  'Day $day\n',
                                  GoogleFonts.manrope(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white70,
                                  ),
                                  children: [
                                    TextSpan(
                                      text:
                                          '${widget.currencySymbol}${widget.dailyData[group.x].amount.toStringAsFixed(2)}',
                                      style: GoogleFonts.manrope(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                interval: _maxY / 4,
                                getTitlesWidget: (value, _) => Text(
                                  '${widget.currencySymbol}${value.toInt()}',
                                  style: GoogleFonts.manrope(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w400,
                                    color: AppTheme.muted,
                                  ),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 22,
                                interval: 5,
                                getTitlesWidget: (value, _) {
                                  final idx = value.toInt();
                                  if (idx >= 0 && idx < widget.dailyData.length) {
                                    final day = widget.dailyData[idx].day;
                                    if (day == 1 ||
                                        day == widget.dailyData.length ||
                                        day % 5 == 0) {
                                      return Text(
                                        '$day',
                                        style: GoogleFonts.manrope(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w400,
                                          color: AppTheme.muted,
                                        ),
                                      );
                                    }
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: FlGridData(
                            drawVerticalLine: false,
                            horizontalInterval: _maxY / 4,
                            getDrawingHorizontalLine: (_) => FlLine(
                              color: const Color(0xFFEEF2F6),
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups:
                              widget.dailyData.asMap().entries.map((entry) {
                            final i = entry.key;
                            final d = entry.value;
                            final isTouched = i == _touchedIndex;
                            final isHighSpend =
                                d.amount > 0 && d.amount > widget.avgDaily * 1.5;
                            return BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: d.amount * _scaleAnim.value,
                                  width: isTouched ? 10 : 7,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                  gradient: LinearGradient(
                                    colors: d.amount == 0
                                        ? [
                                            AppTheme.surfaceVariant,
                                            AppTheme.surfaceVariant,
                                          ]
                                        : isHighSpend
                                            ? [
                                                AppTheme.errorColor.withAlpha(204),
                                                AppTheme.errorColor,
                                              ]
                                            : [
                                                primary.withAlpha(179),
                                                primary,
                                              ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                          extraLinesData: ExtraLinesData(
                            horizontalLines: [
                              HorizontalLine(
                                y: widget.avgDaily,
                                color: AppTheme.warning,
                                strokeWidth: 1.5,
                                dashArray: [6, 4],
                                label: HorizontalLineLabel(show: false),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    _LegendDot(color: AppTheme.primary, label: 'Normal spend'),
                    SizedBox(width: 16),
                    _LegendDot(
                      color: AppTheme.errorColor,
                      label: 'High spend (>1.5× avg)',
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppTheme.muted,
          ),
        ),
      ],
    );
  }
}
