// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// import '../../theme/app_theme.dart';
// import '../../widgets/app_navigation.dart';
// import '../../widgets/ad_banner_widget.dart';
// import '../../services/supabase_service.dart';
// import './widgets/reports_bar_chart_widget.dart';
// import './widgets/reports_category_list_widget.dart';
// import './widgets/reports_kpi_row_widget.dart';
// import './widgets/reports_pie_chart_widget.dart';

// class ReportsScreen extends StatefulWidget {
//   const ReportsScreen({super.key});

//   @override
//   State<ReportsScreen> createState() => _ReportsScreenState();
// }

// class _ReportsScreenState extends State<ReportsScreen> {
//   int _selectedMonthOffset = 0;
//   bool _isLoading = true;
//   String? _errorMessage;

//   double _monthlyBudget = 2000.0;
//   List<DailySpend> _dailyData = [];
//   List<CategorySpend> _categoryData = [];

//   final _supabase = SupabaseService.instance;

//   @override
//   void initState() {
//     super.initState();
//     _loadReportData();
//   }

//   Future<void> _loadReportData() async {
//     if (!mounted) return;
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final now = DateTime.now();
//       final targetDate = DateTime(now.year, now.month + _selectedMonthOffset);
//       final monthYear =
//           '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}';

//       final startOfMonth = DateTime(targetDate.year, targetDate.month, 1);
//       final endOfMonth = DateTime(
//         targetDate.year,
//         targetDate.month + 1,
//         0,
//         23,
//         59,
//         59,
//       );

//       final results = await Future.wait([
//         _supabase.fetchExpensesByDateRange(from: startOfMonth, to: endOfMonth),
//         _supabase.fetchBudget(monthYear),
//       ]);

//       final expensesData = results[0] as List<Map<String, dynamic>>;
//       final budgetData = results[1] as Map<String, dynamic>?;

//       // Build daily spend map
//       final Map<int, double> dailyMap = {};
//       final Map<String, double> categoryMap = {};

//       for (final row in expensesData) {
//         final date = DateTime.parse(row['expense_date'] as String).toLocal();
//         final amount = (row['amount'] as num).toDouble();
//         final category = row['category'] as String? ?? 'Other';

//         dailyMap[date.day] = (dailyMap[date.day] ?? 0) + amount;
//         categoryMap[category] = (categoryMap[category] ?? 0) + amount;
//       }

//       final dailyList = dailyMap.entries
//           .map((e) => DailySpend(day: e.key, amount: e.value))
//           .toList()
//         ..sort((a, b) => a.day.compareTo(b.day));

//       final categoryList = categoryMap.entries
//           .map((e) => CategorySpend(category: e.key, amount: e.value))
//           .toList()
//         ..sort((a, b) => b.amount.compareTo(a.amount));

//       if (!mounted) return;
//       setState(() {
//         _dailyData = dailyList;
//         _categoryData = categoryList;
//         if (budgetData != null) {
//           _monthlyBudget = (budgetData['amount'] as num).toDouble();
//         }
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _errorMessage = 'Failed to load report data. Pull to refresh.';
//         _isLoading = false;
//       });
//     }
//   }

//   double get _totalSpent => _categoryData.fold(0.0, (s, c) => s + c.amount);

//   double get _avgDaily =>
//       _dailyData.isEmpty ? 0 : _totalSpent / _dailyData.length;

//   String _monthLabel(int offset) {
//     final now = DateTime.now();
//     final target = DateTime(now.year, now.month + offset);
//     const months = [
//       'January',
//       'February',
//       'March',
//       'April',
//       'May',
//       'June',
//       'July',
//       'August',
//       'September',
//       'October',
//       'November',
//       'December',
//     ];
//     return '${months[target.month - 1]} ${target.year}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isTablet = MediaQuery.of(context).size.width >= 600;
//     final totalSpent = _totalSpent;
//     final remaining = _monthlyBudget - totalSpent;
//     final avgDaily = _avgDaily;

//     Widget body = RefreshIndicator(
//       color: AppTheme.primary,
//       onRefresh: _loadReportData,
//       child: CustomScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         slivers: [
//           SliverAppBar(
//             backgroundColor: theme.scaffoldBackgroundColor,
//             elevation: 0,
//             scrolledUnderElevation: 0,
//             floating: true,
//             snap: true,
//             titleSpacing: 0,
//             title: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Reports',
//                     style: GoogleFonts.manrope(
//                       fontSize: 26,
//                       fontWeight: FontWeight.w800,
//                       color: theme.colorScheme.onSurface,
//                     ),
//                   ),
//                   Container(
//                     decoration: BoxDecoration(
//                       color: AppTheme.surfaceVariant,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: IconButton(
//                       icon: const Icon(Icons.ios_share_rounded),
//                       color: AppTheme.primary,
//                       iconSize: 20,
//                       onPressed: () {},
//                       tooltip: 'Export report',
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           // Ad banner — top of reports
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
//               child: const AdBannerWidget(),
//             ),
//           ),
//           // Month Selector
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
//               child: _MonthSelector(
//                 label: _monthLabel(_selectedMonthOffset),
//                 onPrevious: () {
//                   setState(() => _selectedMonthOffset--);
//                   _loadReportData();
//                 },
//                 onNext: _selectedMonthOffset < 0
//                     ? () {
//                         setState(() => _selectedMonthOffset++);
//                         _loadReportData();
//                       }
//                     : null,
//               ),
//             ),
//           ),
//           if (_errorMessage != null)
//             SliverToBoxAdapter(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 8,
//                 ),
//                 child: Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: Colors.red.shade200),
//                   ),
//                   child: Text(
//                     _errorMessage!,
//                     style: GoogleFonts.manrope(
//                       fontSize: 13,
//                       color: Colors.red.shade700,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           if (_isLoading)
//             SliverToBoxAdapter(
//               child: Padding(
//                 padding: const EdgeInsets.all(40),
//                 child: Center(
//                   child: CircularProgressIndicator(color: AppTheme.primary),
//                 ),
//               ),
//             )
//           else ...[
//             // KPI Row
//             SliverToBoxAdapter(
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
//                 child: ReportsKpiRowWidget(
//                   totalSpent: totalSpent,
//                   budget: _monthlyBudget,
//                   remaining: remaining,
//                   avgDaily: avgDaily,
//                   isTablet: isTablet,
//                 ),
//               ),
//             ),
//             // Charts section
//             if (isTablet)
//               SliverToBoxAdapter(
//                 child: Padding(
//                   padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         flex: 3,
//                         child: ReportsBarChartWidget(
//                           dailyData: _dailyData,
//                           avgDaily: avgDaily,
//                         ),
//                       ),
//                       const SizedBox(width: 16),
//                       Expanded(
//                         flex: 2,
//                         child: ReportsPieChartWidget(
//                           categoryData: _categoryData,
//                           totalSpent: totalSpent,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               )
//             else ...[
//               SliverToBoxAdapter(
//                 child: Padding(
//                   padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
//                   child: ReportsBarChartWidget(
//                     dailyData: _dailyData,
//                     avgDaily: avgDaily,
//                   ),
//                 ),
//               ),
//               // Ad banner between charts
//               SliverToBoxAdapter(
//                 child: Padding(
//                   padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
//                   child: const AdBannerWidget(),
//                 ),
//               ),
//               SliverToBoxAdapter(
//                 child: Padding(
//                   padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
//                   child: ReportsPieChartWidget(
//                     categoryData: _categoryData,
//                     totalSpent: totalSpent,
//                   ),
//                 ),
//               ),
//             ],
//             // Category breakdown list
//             SliverToBoxAdapter(
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
//                 child: ReportsCategoryListWidget(
//                   categoryData: _categoryData,
//                   totalSpent: totalSpent,
//                 ),
//               ),
//             ),
//           ],
//           const SliverToBoxAdapter(child: SizedBox(height: 100)),
//         ],
//       ),
//     );

//     if (isTablet) {
//       body = Row(
//         children: [
//           AppNavigation(currentIndex: 1),
//           const VerticalDivider(width: 1),
//           Expanded(child: body),
//         ],
//       );
//     }

//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       body: SafeArea(child: body),
//       bottomNavigationBar:
//           isTablet ? null : const AppNavigation(currentIndex: 1),
//     );
//   }
// }

// class DailySpend {
//   final int day;
//   final double amount;

//   DailySpend({required this.day, required this.amount});

//   factory DailySpend.fromMap(Map<String, dynamic> map) => DailySpend(
//         day: map['day'] as int,
//         amount: (map['amount'] as num).toDouble(),
//       );

//   Map<String, dynamic> toMap() => {'day': day, 'amount': amount};
// }

// class CategorySpend {
//   final String category;
//   final double amount;

//   CategorySpend({required this.category, required this.amount});

//   factory CategorySpend.fromMap(Map<String, dynamic> map) => CategorySpend(
//         category: map['category'] as String,
//         amount: (map['amount'] as num).toDouble(),
//       );

//   Map<String, dynamic> toMap() => {'category': category, 'amount': amount};
// }

// class _MonthSelector extends StatelessWidget {
//   final String label;
//   final VoidCallback onPrevious;
//   final VoidCallback? onNext;

//   const _MonthSelector({
//     required this.label,
//     required this.onPrevious,
//     this.onNext,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         IconButton(
//           onPressed: onPrevious,
//           icon: const Icon(Icons.chevron_left_rounded),
//           color: AppTheme.primary,
//           iconSize: 26,
//           style: IconButton.styleFrom(
//             backgroundColor: AppTheme.primaryContainer,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Text(
//           label,
//           style: GoogleFonts.manrope(
//             fontSize: 16,
//             fontWeight: FontWeight.w700,
//             color: const Color(0xFF1A2332),
//           ),
//         ),
//         const SizedBox(width: 12),
//         IconButton(
//           onPressed: onNext,
//           icon: const Icon(Icons.chevron_right_rounded),
//           color: onNext != null ? AppTheme.primary : AppTheme.muted,
//           iconSize: 26,
//           style: IconButton.styleFrom(
//             backgroundColor: onNext != null
//                 ? AppTheme.primaryContainer
//                 : AppTheme.surfaceVariant,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../services/supabase_service.dart';
import './widgets/reports_bar_chart_widget.dart';
import './widgets/reports_category_list_widget.dart';
import './widgets/reports_kpi_row_widget.dart';
import './widgets/reports_pie_chart_widget.dart';

// ─── Data models ──────────────────────────────────────────────────────────────

class DailySpend {
  final int day;
  final double amount; // display currency

  const DailySpend({required this.day, required this.amount});
}

class CategorySpend {
  final String category;
  final double amount; // display currency

  const CategorySpend({required this.category, required this.amount});
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _selectedMonthOffset = 0;
  bool _isLoading = true;
  String? _errorMessage;

  /// Monthly budget stored in USD base.
  double _monthlyBudgetBase = 2000.0;

  /// Raw expense rows from DB (amounts in USD base).
  List<Map<String, dynamic>> _rawExpenses = [];

  final _supabase = SupabaseService.instance;

  // ── Derived values — recomputed whenever currency changes ─────────────────

  String get _code => _supabase.currencyCode;
  String get _sym => _supabase.currencySymbol;

  List<DailySpend> _buildDailyData(int totalDays) {
    final Map<int, double> dailyMap = {};
    for (final row in _rawExpenses) {
      final date =
          DateTime.parse(row['expense_date'] as String).toLocal();
      final usd = (row['amount'] as num).toDouble();
      final display = _supabase.fromBaseAmount(usd, _code);
      dailyMap[date.day] = (dailyMap[date.day] ?? 0) + display;
    }
    return List.generate(
      totalDays,
      (i) => DailySpend(day: i + 1, amount: dailyMap[i + 1] ?? 0),
    );
  }

  List<CategorySpend> _buildCategoryData() {
    final Map<String, double> catMap = {};
    for (final row in _rawExpenses) {
      final usd = (row['amount'] as num).toDouble();
      final display = _supabase.fromBaseAmount(usd, _code);
      final cat = row['category'] as String? ?? 'Other';
      catMap[cat] = (catMap[cat] ?? 0) + display;
    }
    return catMap.entries
        .map((e) => CategorySpend(category: e.key, amount: e.value))
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }

  int get _totalDaysForSelectedMonth {
    final now = DateTime.now();
    final target =
        DateTime(now.year, now.month + _selectedMonthOffset);
    return DateTime(target.year, target.month + 1, 0).day;
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    // Rebuild when currency changes — no data reload needed, just reconvert.
    _supabase.currencyNotifier.addListener(_onCurrencyChanged);
    _loadReportData();
  }

  @override
  void dispose() {
    _supabase.currencyNotifier.removeListener(_onCurrencyChanged);
    super.dispose();
  }

  void _onCurrencyChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadReportData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    if (!_supabase.isAuthenticated) {
      setState(() {
        _errorMessage =
            'You are not signed in. Reports need an authenticated user.';
        _isLoading = false;
      });
      return;
    }

    try {
      final now = DateTime.now();
      final target =
          DateTime(now.year, now.month + _selectedMonthOffset);
      final monthYear =
          '${target.year}-${target.month.toString().padLeft(2, '0')}';
      final startOfMonth = DateTime(target.year, target.month, 1);
      final endOfMonth =
          DateTime(target.year, target.month + 1, 0, 23, 59, 59);

      final results = await Future.wait([
        _supabase.fetchExpensesByDateRange(
            from: startOfMonth, to: endOfMonth),
        _supabase.fetchBudget(monthYear),
      ]);

      final expensesData = results[0] as List<Map<String, dynamic>>;
      final budgetData = results[1] as Map<String, dynamic>?;

      if (!mounted) return;
      setState(() {
        _rawExpenses = expensesData;
        _monthlyBudgetBase = budgetData != null
            ? (budgetData['amount'] as num).toDouble()
            : 2000.0;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load report data. Pull to refresh.';
        _isLoading = false;
      });
    }
  }

  // ── Derived KPI helpers ───────────────────────────────────────────────────

  double get _totalSpent =>
      _rawExpenses.fold(0.0, (s, row) {
        final usd = (row['amount'] as num).toDouble();
        return s + _supabase.fromBaseAmount(usd, _code);
      });

  int get _daysForAverage {
    final now = DateTime.now();
    final target =
        DateTime(now.year, now.month + _selectedMonthOffset);
    if (target.year == now.year && target.month == now.month) {
      return now.day;
    }
    return DateTime(target.year, target.month + 1, 0).day;
  }

  double get _avgDaily =>
      _daysForAverage == 0 ? 0 : _totalSpent / _daysForAverage;

  String _monthLabel(int offset) {
    final now = DateTime.now();
    final target = DateTime(now.year, now.month + offset);
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[target.month - 1]} ${target.year}';
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTablet = MediaQuery.of(context).size.width >= 600;

    final totalDays = _totalDaysForSelectedMonth;
    final dailyData = _buildDailyData(totalDays);
    final categoryData = _buildCategoryData();
    final totalSpent = _totalSpent;
    final budgetDisplay =
        _supabase.fromBaseAmount(_monthlyBudgetBase, _code);
    final remaining = budgetDisplay - totalSpent;
    final avgDaily = _avgDaily;
    final monthLabel = _monthLabel(_selectedMonthOffset);

    Widget body = RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _loadReportData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ── App bar ────────────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            floating: true,
            snap: true,
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reports',
                    style: GoogleFonts.manrope(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.calendar_month_rounded),
                      color: AppTheme.primary,
                      iconSize: 20,
                      onPressed: () {},
                      tooltip: 'Selected month',
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Month selector ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: _MonthSelector(
                label: monthLabel,
                onPrevious: () {
                  setState(() => _selectedMonthOffset--);
                  _loadReportData();
                },
                onNext: _selectedMonthOffset < 0
                    ? () {
                        setState(() => _selectedMonthOffset++);
                        _loadReportData();
                      }
                    : null,
              ),
            ),
          ),

          // ── Error ──────────────────────────────────────────────────────
          if (_errorMessage != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: GoogleFonts.manrope(
                        fontSize: 13, color: Colors.red.shade700),
                  ),
                ),
              ),
            ),

          // ── Loading ────────────────────────────────────────────────────
          if (_isLoading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                    child:
                        CircularProgressIndicator(color: AppTheme.primary)),
              ),
            )

          // ── Content ────────────────────────────────────────────────────
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: ReportsKpiRowWidget(
                  totalSpent: totalSpent,
                  budget: budgetDisplay,
                  remaining: remaining,
                  avgDaily: avgDaily,
                  isTablet: isTablet,
                  currencySymbol: _sym,
                ),
              ),
            ),
            if (isTablet)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: ReportsBarChartWidget(
                          monthLabel: monthLabel,
                          dailyData: dailyData,
                          avgDaily: avgDaily,
                          currencySymbol: _sym,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ReportsPieChartWidget(
                          monthLabel: monthLabel,
                          categoryData: categoryData,
                          totalSpent: totalSpent,
                          currencySymbol: _sym,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: ReportsBarChartWidget(
                    monthLabel: monthLabel,
                    dailyData: dailyData,
                    avgDaily: avgDaily,
                    currencySymbol: _sym,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: ReportsPieChartWidget(
                    monthLabel: monthLabel,
                    categoryData: categoryData,
                    totalSpent: totalSpent,
                    currencySymbol: _sym,
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: ReportsCategoryListWidget(
                  categoryData: categoryData,
                  totalSpent: totalSpent,
                  currencySymbol: _sym,
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );

    if (isTablet) {
      body = Row(
        children: [
          AppNavigation(currentIndex: 1),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(child: body),
      bottomNavigationBar:
          isTablet ? null : const AppNavigation(currentIndex: 1),
    );
  }
}

// ─── Month selector widget ────────────────────────────────────────────────────

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({
    required this.label,
    required this.onPrevious,
    this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left_rounded),
          color: AppTheme.primary,
          iconSize: 26,
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.primaryContainer,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A2332),
          ),
        ),
        const SizedBox(width: 14),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right_rounded),
          color: onNext != null ? AppTheme.primary : AppTheme.muted,
          iconSize: 26,
          style: IconButton.styleFrom(
            backgroundColor: onNext != null
                ? AppTheme.primaryContainer
                : AppTheme.surfaceVariant,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}
