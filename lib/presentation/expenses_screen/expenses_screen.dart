// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

// import '../../theme/app_theme.dart';
// import '../../widgets/app_navigation.dart';
// import '../../widgets/empty_state_widget.dart';
// import '../../widgets/ad_banner_widget.dart';
// import '../../services/supabase_service.dart';
// import './widgets/add_expense_sheet_widget.dart';
// import './widgets/expenses_filter_widget.dart';
// import './widgets/expenses_hero_widget.dart';
// import './widgets/expenses_list_widget.dart';

// enum ExpenseFilter { today, week, month }

// class ExpenseModel {
//   final String id;
//   final String description;
//   final String category;
//   final double amount;
//   final DateTime date;
//   final String note;

//   ExpenseModel({
//     required this.id,
//     required this.description,
//     required this.category,
//     required this.amount,
//     required this.date,
//     this.note = '',
//   });

//   factory ExpenseModel.fromMap(Map<String, dynamic> map) {
//     return ExpenseModel(
//       id: map['id'] as String,
//       description: map['description'] as String,
//       category: map['category'] as String,
//       amount: (map['amount'] as num).toDouble(),
//       date: DateTime.parse(
//         (map['expense_date'] ?? map['date']) as String,
//       ).toLocal(),
//       note: map['note'] as String? ?? '',
//     );
//   }

//   Map<String, dynamic> toMap() => {
//         'id': id,
//         'description': description,
//         'category': category,
//         'amount': amount,
//         'expense_date': date.toIso8601String(),
//         'note': note,
//       };
// }

// class ExpensesScreen extends StatefulWidget {
//   const ExpensesScreen({super.key});

//   @override
//   State<ExpensesScreen> createState() => _ExpensesScreenState();
// }

// class _ExpensesScreenState extends State<ExpensesScreen>
//     with SingleTickerProviderStateMixin {
//   ExpenseFilter _activeFilter = ExpenseFilter.today;
//   List<ExpenseModel> _allExpenses = [];
//   bool _isLoading = true;
//   String? _errorMessage;
//   double _monthlyBudget = 2000.0;

//   RealtimeChannel? _expensesChannel;
//   RealtimeChannel? _budgetsChannel;

//   final _supabase = SupabaseService.instance;

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//     _subscribeToRealtime();
//   }

//   @override
//   void dispose() {
//     if (_expensesChannel != null) {
//       _supabase.unsubscribe(_expensesChannel!);
//     }
//     if (_budgetsChannel != null) {
//       _supabase.unsubscribe(_budgetsChannel!);
//     }
//     super.dispose();
//   }

//   Future<void> _loadData() async {
//     if (!mounted) return;
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
//     try {
//       final now = DateTime.now();
//       final monthYear = '${now.year}-${now.month.toString().padLeft(2, '0')}';

//       final results = await Future.wait([
//         _supabase.fetchExpenses(),
//         _supabase.fetchBudget(monthYear),
//       ]);

//       final expensesData = results[0] as List<Map<String, dynamic>>;
//       final budgetData = results[1] as Map<String, dynamic>?;

//       if (!mounted) return;
//       setState(() {
//         _allExpenses = expensesData.map(ExpenseModel.fromMap).toList();
//         _allExpenses.sort((a, b) => b.date.compareTo(a.date));
//         if (budgetData != null) {
//           _monthlyBudget = (budgetData['amount'] as num).toDouble();
//         }
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _errorMessage = 'Failed to load expenses. Pull to refresh.';
//         _isLoading = false;
//       });
//     }
//   }

//   void _subscribeToRealtime() {
//     if (!_supabase.isAuthenticated) return;

//     _expensesChannel = _supabase.subscribeToExpenses(
//       onInsert: (record) {
//         if (!mounted) return;
//         final expense = ExpenseModel.fromMap(record);
//         setState(() {
//           // Avoid duplicates
//           _allExpenses.removeWhere((e) => e.id == expense.id);
//           _allExpenses.insert(0, expense);
//           _allExpenses.sort((a, b) => b.date.compareTo(a.date));
//         });
//       },
//       onUpdate: (record) {
//         if (!mounted) return;
//         final updated = ExpenseModel.fromMap(record);
//         setState(() {
//           final idx = _allExpenses.indexWhere((e) => e.id == updated.id);
//           if (idx != -1) _allExpenses[idx] = updated;
//           _allExpenses.sort((a, b) => b.date.compareTo(a.date));
//         });
//       },
//       onDelete: (record) {
//         if (!mounted) return;
//         final deletedId = record['id'] as String?;
//         if (deletedId != null) {
//           setState(() {
//             _allExpenses.removeWhere((e) => e.id == deletedId);
//           });
//         }
//       },
//     );

//     _budgetsChannel = _supabase.subscribeToBudgets(
//       onChange: (record) {
//         if (!mounted) return;
//         final amount = record['amount'];
//         if (amount != null) {
//           setState(() {
//             _monthlyBudget = (amount as num).toDouble();
//           });
//         }
//       },
//     );
//   }

//   List<ExpenseModel> get _filteredExpenses {
//     final now = DateTime.now();
//     return _allExpenses.where((e) {
//       switch (_activeFilter) {
//         case ExpenseFilter.today:
//           return e.date.year == now.year &&
//               e.date.month == now.month &&
//               e.date.day == now.day;
//         case ExpenseFilter.week:
//           final weekAgo = now.subtract(const Duration(days: 7));
//           return e.date.isAfter(weekAgo);
//         case ExpenseFilter.month:
//           return e.date.year == now.year && e.date.month == now.month;
//       }
//     }).toList();
//   }

//   double get _todayTotal {
//     final now = DateTime.now();
//     return _allExpenses
//         .where(
//           (e) =>
//               e.date.year == now.year &&
//               e.date.month == now.month &&
//               e.date.day == now.day,
//         )
//         .fold(0.0, (sum, e) => sum + e.amount);
//   }

//   double get _monthTotal {
//     final now = DateTime.now();
//     return _allExpenses
//         .where((e) => e.date.year == now.year && e.date.month == now.month)
//         .fold(0.0, (sum, e) => sum + e.amount);
//   }

//   Future<void> _deleteExpense(String id) async {
//     // Optimistic removal
//     final removed = _allExpenses.firstWhere(
//       (e) => e.id == id,
//       orElse: () => ExpenseModel(
//         id: id,
//         description: '',
//         category: '',
//         amount: 0,
//         date: DateTime.now(),
//       ),
//     );
//     setState(() {
//       _allExpenses.removeWhere((e) => e.id == id);
//     });

//     final success = await _supabase.deleteExpense(id);
//     if (!success && mounted) {
//       // Restore on failure
//       setState(() {
//         _allExpenses.insert(0, removed);
//         _allExpenses.sort((a, b) => b.date.compareTo(a.date));
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'Failed to delete expense',
//             style: GoogleFonts.manrope(
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           backgroundColor: Colors.red.shade600,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           margin: const EdgeInsets.all(16),
//         ),
//       );
//       return;
//     }

//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'Expense deleted',
//             style: GoogleFonts.manrope(
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           backgroundColor: AppTheme.primary,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           margin: const EdgeInsets.all(16),
//         ),
//       );
//     }
//   }

//   void _showAddExpenseSheet() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (ctx) => AddExpenseSheetWidget(
//         onAdd: (expense) async {
//           // Optimistic insert
//           setState(() {
//             _allExpenses.insert(0, expense);
//             _allExpenses.sort((a, b) => b.date.compareTo(a.date));
//           });

//           final result = await _supabase.addExpense(
//             description: expense.description,
//             category: expense.category,
//             amount: expense.amount,
//             expenseDate: expense.date,
//             note: expense.note,
//           );

//           if (result == null && mounted) {
//             // Remove optimistic entry on failure
//             setState(() {
//               _allExpenses.removeWhere((e) => e.id == expense.id);
//             });
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(
//                   'Failed to save expense',
//                   style: GoogleFonts.manrope(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 backgroundColor: Colors.red.shade600,
//                 behavior: SnackBarBehavior.floating,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 margin: const EdgeInsets.all(16),
//               ),
//             );
//           } else if (result != null && mounted) {
//             // Replace optimistic entry with real DB record
//             final saved = ExpenseModel.fromMap(result);
//             setState(() {
//               _allExpenses.removeWhere((e) => e.id == expense.id);
//               _allExpenses.insert(0, saved);
//               _allExpenses.sort((a, b) => b.date.compareTo(a.date));
//             });
//           }
//         },
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isTablet = MediaQuery.of(context).size.width >= 600;
//     final filtered = _filteredExpenses;

//     Widget body = RefreshIndicator(
//       color: AppTheme.primary,
//       onRefresh: _loadData,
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
//                     'Expenses',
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
//                       icon: const Icon(Icons.tune_rounded),
//                       color: AppTheme.primary,
//                       iconSize: 22,
//                       onPressed: () {},
//                       tooltip: 'Filter options',
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           // Ad banner — top of screen
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
//               child: const AdBannerWidget(),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
//               child: ExpensesHeroWidget(
//                 todayTotal: _todayTotal,
//                 monthTotal: _monthTotal,
//                 monthlyBudget: _monthlyBudget,
//                 isLoading: _isLoading,
//               ),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
//               child: ExpensesFilterWidget(
//                 activeFilter: _activeFilter,
//                 onFilterChanged: (f) {
//                   setState(() => _activeFilter = f);
//                 },
//               ),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     _filterLabel,
//                     style: GoogleFonts.manrope(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: theme.colorScheme.onSurface,
//                     ),
//                   ),
//                   Text(
//                     '${filtered.length} transactions',
//                     style: GoogleFonts.manrope(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w500,
//                       color: AppTheme.muted,
//                     ),
//                   ),
//                 ],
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
//             SliverList(
//               delegate: SliverChildBuilderDelegate(
//                 (_, i) => Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 6,
//                   ),
//                   child: Container(
//                     height: 76,
//                     decoration: BoxDecoration(
//                       color: AppTheme.surface,
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                   ),
//                 ),
//                 childCount: 5,
//               ),
//             )
//           else if (filtered.isEmpty)
//             SliverFillRemaining(
//               child: EmptyStateWidget(
//                 icon: Icons.receipt_long_rounded,
//                 title: 'No expenses here',
//                 description:
//                     'Tap the + button below to log your first expense for this period.',
//                 ctaLabel: 'Add Expense',
//                 onCta: _showAddExpenseSheet,
//               ),
//             )
//           else
//             SliverPadding(
//               padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
//               sliver: ExpensesListWidget(
//                 expenses: filtered,
//                 isTablet: isTablet,
//                 onDelete: _deleteExpense,
//               ),
//             ),
//         ],
//       ),
//     );

//     if (isTablet) {
//       body = Row(
//         children: [
//           AppNavigation(currentIndex: 0),
//           const VerticalDivider(width: 1),
//           Expanded(child: body),
//         ],
//       );
//     }

//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       body: SafeArea(child: body),
//       bottomNavigationBar:
//           isTablet ? null : const AppNavigation(currentIndex: 0),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: _showAddExpenseSheet,
//         icon: const Icon(Icons.add_rounded),
//         label: Text(
//           'Add Expense',
//           style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w600),
//         ),
//         backgroundColor: AppTheme.primary,
//         foregroundColor: Colors.white,
//       ),
//     );
//   }

//   String get _filterLabel {
//     switch (_activeFilter) {
//       case ExpenseFilter.today:
//         return "Today's Transactions";
//       case ExpenseFilter.week:
//         return 'Last 7 Days';
//       case ExpenseFilter.month:
//         return 'This Month';
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/empty_state_widget.dart';
// import '../../widgets/ad_banner_widget.dart';
import '../../services/supabase_service.dart';
import './widgets/add_expense_sheet_widget.dart';
import './widgets/expenses_filter_widget.dart';
import './widgets/expenses_hero_widget.dart';
import './widgets/expenses_list_widget.dart';

enum ExpenseFilter { today, week, month }

class ExpenseModel {
  final String id;
  final String description;
  final String category;
  final double amount;
  final DateTime date;
  final String note;

  ExpenseModel({
    required this.id,
    required this.description,
    required this.category,
    required this.amount,
    required this.date,
    this.note = '',
  });

  // factory ExpenseModel.fromMap(Map<String, dynamic> map) {
  //   final rawAmount = map['amount'];
  //   final amount = rawAmount is num
  //       ? rawAmount.toDouble()
  //       : double.tryParse(rawAmount?.toString() ?? '') ?? 0.0;

  //   final rawDate = map['expense_date'] ?? map['date'];
  //   final date = rawDate is DateTime
  //       ? rawDate.toLocal()
  //       : DateTime.tryParse(rawDate?.toString() ?? '')?.toLocal() ??
  //           DateTime.now();

  //   return ExpenseModel(
  //     id: map['id'] as String,
  //     description: map['description'] as String,
  //     category: map['category'] as String,
  //     amount: amount,
  //     date: date,
  //     note: map['note'] as String? ?? '',
  //   );
  // }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    final rawAmount = map['amount'];
    final amount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '') ?? 0.0;

    final rawDate = map['expense_date'] ?? map['date'];

    DateTime parsedDate;
    if (rawDate is DateTime) {
      parsedDate = rawDate.toLocal();
    } else {
      final raw = rawDate?.toString().trim() ?? '';
      final normalizedRaw = raw.contains(' ') && !raw.contains('T')
          ? raw.replaceFirst(' ', 'T')
          : raw;

      parsedDate =
          DateTime.tryParse(normalizedRaw)?.toLocal() ?? DateTime.now();
    }

    return ExpenseModel(
      id: map['id'].toString(),
      description: map['description'] as String,
      category: map['category'] as String,
      amount: amount,
      date: parsedDate,
      note: map['note'] as String? ?? '',
    );
  }
  Map<String, dynamic> toMap() => {
        'id': id,
        'description': description,
        'category': category,
        'amount': amount,
        'expense_date': date.toIso8601String(),
        'note': note,
      };

  double displayAmount(String currencyCode) {
    return SupabaseService.instance.convertFromBaseAmount(amount, currencyCode);
  }
}

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  ExpenseFilter _activeFilter = ExpenseFilter.today;
  List<ExpenseModel> _allExpenses = [];
  bool _isLoading = true;
  String? _errorMessage;
  double _monthlyBudget = 2000.0;
  final double _dailyLimit = 0.0;
  String _currencyCode = 'USD';
  bool _hasCurrencyConfigured = false;

  String get _currencySymbol =>
      SupabaseService.currencySymbols[_currencyCode] ?? '\$';

  bool _isSameLocalDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();

    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }

  // double get _todayTotalBase {
  //   final now = DateTime.now();
  //   return _allExpenses
  //       .where(
  //         (e) =>
  //             e.date.year == now.year &&
  //             e.date.month == now.month &&
  //             e.date.day == now.day,
  //       )
  //       .fold(0.0, (sum, e) => sum + e.amount);
  // }
  double get _todayTotalBase {
    final now = DateTime.now();
    return _allExpenses
        .where((e) => _isSameLocalDay(e.date, now))
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get _monthTotalBase {
    final now = DateTime.now();
    return _allExpenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get _todayTotal =>
      _supabase.convertFromBaseAmount(_todayTotalBase, _currencyCode);

  double get _monthTotal =>
      _supabase.convertFromBaseAmount(_monthTotalBase, _currencyCode);

  double get _monthlyBudgetDisplay =>
      _supabase.convertFromBaseAmount(_monthlyBudget, _currencyCode);

  RealtimeChannel? _expensesChannel;
  RealtimeChannel? _budgetsChannel;

  final _supabase = SupabaseService.instance;

  @override
  void initState() {
    super.initState();
    _supabase.currencyNotifier.addListener(_onCurrencyChanged);
    _bootstrap();
  }

  @override
  void dispose() {
    _supabase.currencyNotifier.removeListener(_onCurrencyChanged);
    if (_expensesChannel != null) {
      _supabase.unsubscribe(_expensesChannel!);
    }
    if (_budgetsChannel != null) {
      _supabase.unsubscribe(_budgetsChannel!);
    }
    super.dispose();
  }

  void _onCurrencyChanged() {
    if (!mounted) return;
    setState(() {
      _currencyCode = _supabase.currencyCode;
      _hasCurrencyConfigured =
          _supabase.hasStoredCurrency || _currencyCode != 'USD';
    });
  }

  Future<void> _bootstrap() async {
    await _supabase.ensureDebugDemoSession();
    await _supabase.loadUserCurrency();
    await _supabase.updateLiveCurrencyRates();
    _subscribeToRealtime();
    await _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final signedIn = await _supabase.ensureDebugDemoSession();
    if (!signedIn && !_supabase.isAuthenticated) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'You are not signed in. Add a login screen or use the demo account for testing.';
        _isLoading = false;
      });
      return;
    }

    try {
      final now = DateTime.now();
      final monthYear = '${now.year}-${now.month.toString().padLeft(2, '0')}';

      final results = await Future.wait([
        _supabase.fetchExpenses(),
        _supabase.fetchBudget(monthYear),
      ]);

      final expensesData = results[0] as List<Map<String, dynamic>>;
      final budgetData = results[1] as Map<String, dynamic>?;

      if (!mounted) return;
      setState(() {
        _allExpenses = expensesData.map(ExpenseModel.fromMap).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        _monthlyBudget = budgetData != null
            ? (budgetData['amount'] as num).toDouble()
            : 2000.0;
        _currencyCode = _supabase.currencyCode;
        _hasCurrencyConfigured =
            _supabase.hasStoredCurrency || _currencyCode != 'USD';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load expenses. Pull to refresh.';
        _isLoading = false;
      });
    }
  }

  void _subscribeToRealtime() {
    if (!_supabase.isAuthenticated) return;

    _expensesChannel = _supabase.subscribeToExpenses(
      onInsert: (record) {
        if (!mounted) return;
        final expense = ExpenseModel.fromMap(record);
        setState(() {
          _allExpenses.removeWhere((e) => e.id == expense.id);
          _allExpenses.insert(0, expense);
          _allExpenses.sort((a, b) => b.date.compareTo(a.date));
        });
      },
      onUpdate: (record) {
        if (!mounted) return;
        final updated = ExpenseModel.fromMap(record);
        setState(() {
          final idx = _allExpenses.indexWhere((e) => e.id == updated.id);
          if (idx != -1) _allExpenses[idx] = updated;
          _allExpenses.sort((a, b) => b.date.compareTo(a.date));
        });
      },
      onDelete: (record) {
        if (!mounted) return;
        final deletedId = record['id'] as String?;
        if (deletedId != null) {
          setState(() {
            _allExpenses.removeWhere((e) => e.id == deletedId);
          });
        }
      },
    );

    _budgetsChannel = _supabase.subscribeToBudgets(
      onChange: (record) {
        if (!mounted) return;
        final amount = record['amount'];
        if (amount != null) {
          setState(() {
            _monthlyBudget = (amount as num).toDouble();
          });
        }
      },
    );
  }

  void _showEditLimitsDialog() {
    String selectedCurrency = _currencyCode;
    final monthlyController = TextEditingController(
      text: _supabase
          .convertFromBaseAmount(_monthlyBudget, selectedCurrency)
          .toStringAsFixed(0),
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Edit monthly budget'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: monthlyController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Monthly budget',
                      prefixText:
                          SupabaseService.currencySymbols[selectedCurrency] ??
                              '\$',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedCurrency,
                    decoration: const InputDecoration(
                      labelText: 'Currency',
                    ),
                    items: SupabaseService.currencySymbols.keys
                        .map((code) => DropdownMenuItem(
                              value: code,
                              child: Text(code),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedCurrency = value;
                          monthlyController.text = _supabase
                              .convertFromBaseAmount(_monthlyBudget, value)
                              .toStringAsFixed(0);
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final monthlyValue =
                        double.tryParse(monthlyController.text);
                    final currencyChanged = selectedCurrency != _currencyCode;
                    final currentBudgetDisplay =
                        _supabase.convertFromBaseAmount(
                            _monthlyBudget, selectedCurrency);
                    final monthlyChanged = monthlyValue != null &&
                        monthlyValue > 0 &&
                        (monthlyValue - currentBudgetDisplay).abs() > 0.009;

                    if (monthlyValue == null || monthlyValue <= 0) {
                      _showSnack('Enter a valid monthly budget.',
                          isError: true);
                      return;
                    }

                    final budgetBase = _supabase.convertToBaseAmount(
                      monthlyValue,
                      selectedCurrency,
                    );
                    bool budgetSaved = true;
                    if (monthlyChanged) {
                      final now = DateTime.now();
                      final monthYear =
                          '${now.year}-${now.month.toString().padLeft(2, '0')}';
                      final result = await _supabase.upsertBudget(
                        monthYear: monthYear,
                        amount: budgetBase,
                      );
                      budgetSaved = result != null;
                    }

                    if (currencyChanged) {
                      await _supabase.setUserCurrency(selectedCurrency);
                    }

                    if (!budgetSaved) {
                      if (currencyChanged) {
                        setState(() {
                          _currencyCode = selectedCurrency;
                          _hasCurrencyConfigured = true;
                        });
                      }
                      _showSnack(
                        currencyChanged
                            ? 'Currency changed, but budget save failed.'
                            : 'Unable to save monthly budget.',
                        isError: true,
                      );
                      return;
                    }

                    setState(() {
                      if (monthlyChanged) {
                        _monthlyBudget = budgetBase;
                      }
                      if (currencyChanged) {
                        _currencyCode = selectedCurrency;
                        _hasCurrencyConfigured = true;
                      }
                    });

                    if (!mounted) return;
                    Navigator.of(context).pop();

                    if (monthlyChanged && currencyChanged) {
                      _showSnack('Monthly budget and currency updated.');
                    } else if (monthlyChanged) {
                      _showSnack('Monthly budget updated.');
                    } else if (currencyChanged) {
                      _showSnack('Currency updated.');
                    } else {
                      _showSnack('No changes were made.');
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showLimitWarningDialog() {
    final warningMessages = <String>[];
    if (_dailyLimit > 0 && _todayTotal > _dailyLimit) {
      warningMessages.add('Your daily limit has been exceeded.');
    }
    if (_monthlyBudget > 0 && _monthTotal > _monthlyBudgetDisplay) {
      warningMessages.add('Your monthly budget has been exceeded.');
    }

    if (warningMessages.isEmpty) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Budget warning'),
          content: Text(warningMessages.join(' ')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _confirmOverBudgetExpense(ExpenseModel expense) async {
    final now = DateTime.now();
    if (expense.date.year != now.year || expense.date.month != now.month) {
      return true;
    }

    final projectedMonthTotal = _monthTotal + expense.amount;
    if (projectedMonthTotal <= _monthlyBudgetDisplay) {
      return true;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Monthly budget exceeded'),
          content: Text(
            'Adding this expense will exceed your monthly budget. Do you still want to save it?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('No'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    return confirmed == true;
  }

  // List<ExpenseModel> get _filteredExpenses {
  //   final now = DateTime.now();
  //   return _allExpenses.where((e) {
  //     switch (_activeFilter) {
  //       case ExpenseFilter.today:
  //         return e.date.year == now.year &&
  //             e.date.month == now.month &&
  //             e.date.day == now.day;
  //       case ExpenseFilter.week:
  //         final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
  //         return !e.date.isBefore(
  //           DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day),
  //         );
  //       case ExpenseFilter.month:
  //         return e.date.year == now.year && e.date.month == now.month;
  //     }
  //   }).toList();
  // }

  List<ExpenseModel> get _filteredExpenses {
    final now = DateTime.now();
    return _allExpenses.where((e) {
      switch (_activeFilter) {
        case ExpenseFilter.today:
          return _isSameLocalDay(e.date, now);

        case ExpenseFilter.week:
          final startOfWeek = DateTime(
            now.year,
            now.month,
            now.day,
          ).subtract(Duration(days: now.weekday - 1));

          final endOfWeek = startOfWeek.add(const Duration(days: 7));
          final expenseDate = e.date.toLocal();

          return !expenseDate.isBefore(startOfWeek) &&
              expenseDate.isBefore(endOfWeek);

        case ExpenseFilter.month:
          final expenseDate = e.date.toLocal();
          return expenseDate.year == now.year && expenseDate.month == now.month;
      }
    }).toList();
  }

  Future<void> _deleteExpense(String id) async {
    final removed = _allExpenses.firstWhere(
      (e) => e.id == id,
      orElse: () => ExpenseModel(
        id: id,
        description: '',
        category: '',
        amount: 0,
        date: DateTime.now(),
      ),
    );

    setState(() {
      _allExpenses.removeWhere((e) => e.id == id);
    });

    final success = await _supabase.deleteExpense(id);
    if (!success && mounted) {
      setState(() {
        _allExpenses.insert(0, removed);
        _allExpenses.sort((a, b) => b.date.compareTo(a.date));
      });
      _showSnack('Failed to delete expense', isError: true);
      return;
    }

    if (mounted) {
      _showSnack('Expense deleted');
    }
  }

  // Future<bool> _saveExpense(ExpenseModel expense) async {
  //   final signedIn = await _supabase.ensureDebugDemoSession();
  //   if (!signedIn && !_supabase.isAuthenticated) {
  //     _showSnack('Please sign in before saving an expense.', isError: true);
  //     return false;
  //   }

  //   setState(() {
  //     _allExpenses.insert(0, expense);
  //     _allExpenses.sort((a, b) => b.date.compareTo(a.date));
  //   });

  //   final expenseToSave = ExpenseModel(
  //     id: expense.id,
  //     description: expense.description,
  //     category: expense.category,
  //     amount: _supabase.convertToBaseAmount(expense.amount, _currencyCode),
  //     date: expense.date,
  //     note: expense.note,
  //   );

  //   final result = await _supabase.addExpense(
  //     description: expenseToSave.description,
  //     category: expenseToSave.category,
  //     amount: expenseToSave.amount,
  //     expenseDate: expenseToSave.date,
  //     note: expenseToSave.note,
  //   );

  //   if (result == null && mounted) {
  //     setState(() {
  //       _allExpenses.removeWhere((e) => e.id == expense.id);
  //     });
  //     _showSnack('Failed to save expense', isError: true);
  //     return false;
  //   }

  //   if (result != null && mounted) {
  //     final saved = ExpenseModel.fromMap(result);
  //     setState(() {
  //       _allExpenses.removeWhere((e) => e.id == expense.id);
  //       _allExpenses.insert(0, saved);
  //       _allExpenses.sort((a, b) => b.date.compareTo(a.date));
  //     });
  //     _showLimitWarningDialog();
  //   }

  //   return true;
  // }


  Future<bool?> _saveExpense(ExpenseModel expense) async {
    final signedIn = await _supabase.ensureDebugDemoSession();
    if (!signedIn && !_supabase.isAuthenticated) {
      _showSnack('Please sign in before saving an expense.', isError: true);
      return false;
    }

    if (!await _confirmOverBudgetExpense(expense)) {
      return null;
    }

    setState(() {
      _allExpenses.insert(0, expense);
      _allExpenses.sort((a, b) => b.date.compareTo(a.date));
    });

    final expenseToSave = ExpenseModel(
      id: expense.id,
      description: expense.description,
      category: expense.category,
      amount: _supabase.convertToBaseAmount(expense.amount, _currencyCode),
      date: expense.date,
      note: expense.note,
    );

    final result = await _supabase.addExpense(
      description: expenseToSave.description,
      category: expenseToSave.category,
      amount: expenseToSave.amount,
      expenseDate: expenseToSave.date,
      note: expenseToSave.note,
    );

    if (result == null && mounted) {
      setState(() {
        _allExpenses.removeWhere((e) => e.id == expense.id);
      });
      _showSnack('Failed to save expense', isError: true);
      return false;
    }

    if (result != null && mounted) {
      final saved = ExpenseModel.fromMap(result);
      setState(() {
        _allExpenses.removeWhere((e) => e.id == expense.id);
        _allExpenses.removeWhere((e) => e.id == saved.id);
        _allExpenses.insert(0, saved);
        _allExpenses.sort((a, b) => b.date.compareTo(a.date));
      });

      _loadData(); // refresh asynchronously so the sheet can close immediately
      _showLimitWarningDialog();
    }

    return true;
  }


  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: isError ? Colors.red.shade600 : AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      ),
    );
  }

  void _showAddExpenseSheet() {
    if (!_hasCurrencyConfigured) {
      _showCurrencySelectionRequiredDialog();
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddExpenseSheetWidget(
        currencySymbol: _currencySymbol,
        onAdd: _saveExpense,
      ),
    );
  }

  void _showCurrencySelectionRequiredDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Select your currency'),
          content: const Text(
            'Please add your currency before recording your first expense.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _showEditLimitsDialog();
              },
              child: const Text('Set Currency'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final filtered = _filteredExpenses;

    Widget body = RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _loadData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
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
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.surfaceVariant,
                      foregroundColor: AppTheme.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Expense'),
                    onPressed: _showAddExpenseSheet,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: ExpensesHeroWidget(
                todayTotal: _todayTotal,
                monthTotal: _monthTotal,
                monthlyBudget: _monthlyBudgetDisplay,
                dailyLimit: _dailyLimit,
                currencySymbol: _currencySymbol,
                onEditLimits: _showEditLimitsDialog,
                isLoading: _isLoading,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: ExpensesFilterWidget(
                activeFilter: _activeFilter,
                onFilterChanged: (f) {
                  setState(() => _activeFilter = f);
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _filterLabel,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    '${filtered.length} transactions',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_errorMessage != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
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
                      fontSize: 13,
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
              ),
            ),
          if (_isLoading)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Container(
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                childCount: 5,
              ),
            )
          else if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateWidget(
                icon: Icons.receipt_long_rounded,
                title: 'No expenses here',
                description:
                    'Tap the button below to log your first expense for this period.',
                ctaLabel: 'Add Expense',
                onCta: _showAddExpenseSheet,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 140),
              sliver: ExpensesListWidget(
                expenses: filtered,
                isTablet: isTablet,
                currencySymbol: _currencySymbol,
                currencyCode: _currencyCode,
                onDelete: _deleteExpense,
              ),
            ),
        ],
      ),
    );

    if (isTablet) {
      body = Row(
        children: [
          AppNavigation(currentIndex: 0),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(child: body),
      bottomNavigationBar:
          isTablet ? null : const AppNavigation(currentIndex: 0),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: isTablet
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: FloatingActionButton.extended(
                onPressed: _showAddExpenseSheet,
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  'Add Expense',
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
    );
  }

  String get _filterLabel {
    switch (_activeFilter) {
      case ExpenseFilter.today:
        return "Today's Transactions";
      case ExpenseFilter.week:
        return 'This Week';
      case ExpenseFilter.month:
        return 'This Month';
    }
  }
}
