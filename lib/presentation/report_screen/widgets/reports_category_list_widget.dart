// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../../theme/app_theme.dart';
// import '../report_screen.dart';

// class ReportsCategoryListWidget extends StatefulWidget {
//   final List<CategorySpend> categoryData;
//   final double totalSpent;

//   const ReportsCategoryListWidget({
//     super.key,
//     required this.categoryData,
//     required this.totalSpent,
//   });

//   @override
//   State<ReportsCategoryListWidget> createState() =>
//       _ReportsCategoryListWidgetState();
// }

// class _ReportsCategoryListWidgetState extends State<ReportsCategoryListWidget> {
//   @override
//   Widget build(BuildContext context) {
//     final sorted = List<CategorySpend>.from(widget.categoryData)
//       ..sort((a, b) => b.amount.compareTo(a.amount));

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
//               Text(
//                 'Category Breakdown',
//                 style: GoogleFonts.manrope(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w700,
//                   color: const Color(0xFF1A2332),
//                 ),
//               ),
//               Text(
//                 '${sorted.length} categories',
//                 style: GoogleFonts.manrope(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w500,
//                   color: AppTheme.muted,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           ...sorted.asMap().entries.map((entry) {
//             final i = entry.key;
//             final cat = entry.value;
//             return _CategoryRowItem(
//               category: cat,
//               totalSpent: widget.totalSpent,
//               rank: i + 1,
//               animationDelay: i * 60,
//             );
//           }),
//         ],
//       ),
//     );
//   }
// }

// class _CategoryRowItem extends StatefulWidget {
//   final CategorySpend category;
//   final double totalSpent;
//   final int rank;
//   final int animationDelay;

//   const _CategoryRowItem({
//     required this.category,
//     required this.totalSpent,
//     required this.rank,
//     required this.animationDelay,
//   });

//   @override
//   State<_CategoryRowItem> createState() => _CategoryRowItemState();
// }

// class _CategoryRowItemState extends State<_CategoryRowItem>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _barAnim;
//   late Animation<double> _fadeAnim;

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     );
//     _barAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
//     _fadeAnim = CurvedAnimation(
//       parent: _controller,
//       curve: Curves.easeOutCubic,
//     );

//     Future.delayed(
//       Duration(milliseconds: widget.animationDelay.clamp(0, 400)),
//       () {
//         if (mounted) _controller.forward();
//       },
//     );
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final pct = widget.totalSpent > 0
//         ? widget.category.amount / widget.totalSpent
//         : 0.0;
//     final color =
//         AppTheme.categoryColors[widget.category.category] ?? AppTheme.catOther;
//     final icon =
//         AppTheme.categoryIcons[widget.category.category] ??
//         Icons.more_horiz_rounded;
//     final isTopSpend = widget.rank == 1;

//     return FadeTransition(
//       opacity: _fadeAnim,
//       child: Padding(
//         padding: const EdgeInsets.only(bottom: 14),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Container(
//                   width: 38,
//                   height: 38,
//                   decoration: BoxDecoration(
//                     color: color.withAlpha(36),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Icon(icon, color: color, size: 18),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Row(
//                             children: [
//                               Text(
//                                 widget.category.category,
//                                 style: GoogleFonts.manrope(
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w600,
//                                   color: const Color(0xFF1A2332),
//                                 ),
//                               ),
//                               if (isTopSpend) ...[
//                                 const SizedBox(width: 6),
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 6,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: AppTheme.warningContainer,
//                                     borderRadius: BorderRadius.circular(100),
//                                   ),
//                                   child: Text(
//                                     'Top',
//                                     style: GoogleFonts.manrope(
//                                       fontSize: 9,
//                                       fontWeight: FontWeight.w700,
//                                       color: AppTheme.warning,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ],
//                           ),
//                           Row(
//                             children: [
//                               Text(
//                                 '\$${widget.category.amount.toStringAsFixed(2)}',
//                                 style: GoogleFonts.manrope(
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF1A2332),
//                                   fontFeatures: const [
//                                     FontFeature.tabularFigures(),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(width: 6),
//                               Text(
//                                 '${(pct * 100).toStringAsFixed(0)}%',
//                                 style: GoogleFonts.manrope(
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w500,
//                                   color: AppTheme.muted,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(100),
//                         child: AnimatedBuilder(
//                           animation: _barAnim,
//                           builder: (context, _) {
//                             return LinearProgressIndicator(
//                               value: pct * _barAnim.value,
//                               backgroundColor: color.withAlpha(31),
//                               valueColor: AlwaysStoppedAnimation<Color>(color),
//                               minHeight: 6,
//                             );
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../report_screen.dart';

class ReportsCategoryListWidget extends StatefulWidget {
  final List<CategorySpend> categoryData;
  final double totalSpent;
  final String currencySymbol;

  const ReportsCategoryListWidget({
    super.key,
    required this.categoryData,
    required this.totalSpent,
    required this.currencySymbol,
  });

  @override
  State<ReportsCategoryListWidget> createState() =>
      _ReportsCategoryListWidgetState();
}

class _ReportsCategoryListWidgetState extends State<ReportsCategoryListWidget> {
  @override
  Widget build(BuildContext context) {
    final sorted = List<CategorySpend>.from(widget.categoryData)
      ..sort((a, b) => b.amount.compareTo(a.amount));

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
                  'Category Breakdown',
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A2332),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'No category summary available yet.',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.muted,
                      ),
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
                    Text(
                      'Category Breakdown',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A2332),
                      ),
                    ),
                    Text(
                      '${sorted.length} categories',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...sorted.asMap().entries.map((entry) {
                  final i = entry.key;
                  final cat = entry.value;
                  return _CategoryRowItem(
                    category: cat,
                    totalSpent: widget.totalSpent,
                    currencySymbol: widget.currencySymbol,
                    rank: i + 1,
                    animationDelay: i * 60,
                  );
                }),
              ],
            ),
    );
  }
}

class _CategoryRowItem extends StatefulWidget {
  final CategorySpend category;
  final double totalSpent;
  final int rank;
  final int animationDelay;
  final String currencySymbol;

  const _CategoryRowItem({
    required this.category,
    required this.totalSpent,
    required this.currencySymbol,
    required this.rank,
    required this.animationDelay,
  });

  @override
  State<_CategoryRowItem> createState() => _CategoryRowItemState();
}

class _CategoryRowItemState extends State<_CategoryRowItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _barAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _barAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    Future.delayed(
      Duration(milliseconds: widget.animationDelay.clamp(0, 400)),
      () {
        if (mounted) _controller.forward();
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pct = widget.totalSpent > 0
        ? widget.category.amount / widget.totalSpent
        : 0.0;
    final color =
        AppTheme.categoryColors[widget.category.category] ?? AppTheme.catOther;
    final icon =
        AppTheme.categoryIcons[widget.category.category] ??
        Icons.more_horiz_rounded;
    final isTopSpend = widget.rank == 1;

    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withAlpha(36),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    widget.category.category,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.manrope(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1A2332),
                                    ),
                                  ),
                                ),
                                if (isTopSpend) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.warningContainer,
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    child: Text(
                                      'Top',
                                      style: GoogleFonts.manrope(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.warning,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${widget.currencySymbol}${widget.category.amount.toStringAsFixed(2)}',
                                style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1A2332),
                                ),
                              ),
                              Text(
                                '${(pct * 100).toStringAsFixed(0)}%',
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
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: AnimatedBuilder(
                          animation: _barAnim,
                          builder: (context, _) {
                            return LinearProgressIndicator(
                              value: pct * _barAnim.value,
                              backgroundColor: color.withAlpha(31),
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                              minHeight: 6,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
