// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../../theme/app_theme.dart';
// import '../expenses_screen.dart';

// class AddExpenseSheetWidget extends StatefulWidget {
//   final ValueChanged<ExpenseModel> onAdd;

//   const AddExpenseSheetWidget({super.key, required this.onAdd});

//   @override
//   State<AddExpenseSheetWidget> createState() => _AddExpenseSheetWidgetState();
// }

// class _AddExpenseSheetWidgetState extends State<AddExpenseSheetWidget> {
//   // TODO: Replace with Riverpod/Bloc for production
//   final _formKey = GlobalKey<FormState>();
//   final _descController = TextEditingController();
//   final _amountController = TextEditingController();
//   final _noteController = TextEditingController();
//   String _selectedCategory = 'Food';
//   DateTime _selectedDate = DateTime.now();
//   bool _isSubmitting = false;

//   final List<String> _categories = [
//     'Food',
//     'Transport',
//     'Shopping',
//     'Health',
//     'Entertainment',
//     'Bills',
//     'Other',
//   ];

//   @override
//   void dispose() {
//     _descController.dispose();
//     _amountController.dispose();
//     _noteController.dispose();
//     super.dispose();
//   }

//   void _submit() async {
//     if (!_formKey.currentState!.validate()) return;
//     // TODO: Replace with Riverpod/Bloc for production
//     setState(() => _isSubmitting = true);
//     await Future.delayed(const Duration(milliseconds: 400));

//     final expense = ExpenseModel(
//       id: 'e${DateTime.now().millisecondsSinceEpoch}',
//       description: _descController.text.trim(),
//       category: _selectedCategory,
//       amount: double.parse(_amountController.text.trim()),
//       date: _selectedDate,
//       note: _noteController.text.trim(),
//     );
//     widget.onAdd(expense);
//     if (mounted) Navigator.pop(context);
//   }

//   Future<void> _pickDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _selectedDate,
//       firstDate: DateTime(2024),
//       lastDate: DateTime.now(),
//       builder: (context, child) => Theme(
//         data: Theme.of(context).copyWith(
//           colorScheme: Theme.of(
//             context,
//           ).colorScheme.copyWith(primary: AppTheme.primary),
//         ),
//         child: child!,
//       ),
//     );
//     if (picked != null) {
//       // TODO: Replace with Riverpod/Bloc for production
//       setState(() => _selectedDate = picked);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isTablet = MediaQuery.of(context).size.width >= 600;
//     final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

//     return Container(
//       margin: isTablet
//           ? EdgeInsets.symmetric(
//               horizontal: (MediaQuery.of(context).size.width - 500) / 2,
//               vertical: 40,
//             )
//           : EdgeInsets.zero,
//       decoration: BoxDecoration(
//         color: theme.scaffoldBackgroundColor,
//         borderRadius: isTablet
//             ? BorderRadius.circular(24)
//             : const BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       child: Padding(
//         padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomPadding),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 12),
//               Center(
//                 child: Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                     color: AppTheme.outline.withAlpha(128),
//                     borderRadius: BorderRadius.circular(100),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Text(
//                 'Add Expense',
//                 style: GoogleFonts.manrope(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w800,
//                   color: theme.colorScheme.onSurface,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               // Amount field — prominent
//               Container(
//                 decoration: BoxDecoration(
//                   color: AppTheme.primaryContainer,
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 16,
//                 ),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Text(
//                       '\$',
//                       style: GoogleFonts.manrope(
//                         fontSize: 32,
//                         fontWeight: FontWeight.w700,
//                         color: AppTheme.primary,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: TextFormField(
//                         controller: _amountController,
//                         keyboardType: const TextInputType.numberWithOptions(
//                           decimal: true,
//                         ),
//                         inputFormatters: [
//                           FilteringTextInputFormatter.allow(
//                             RegExp(r'^\d+\.?\d{0,2}'),
//                           ),
//                         ],
//                         style: GoogleFonts.manrope(
//                           fontSize: 32,
//                           fontWeight: FontWeight.w700,
//                           color: AppTheme.primary,
//                           fontFeatures: const [FontFeature.tabularFigures()],
//                         ),
//                         decoration: InputDecoration(
//                           hintText: '0.00',
//                           hintStyle: GoogleFonts.manrope(
//                             fontSize: 32,
//                             fontWeight: FontWeight.w700,
//                             color: AppTheme.primary.withAlpha(89),
//                           ),
//                           border: InputBorder.none,
//                           enabledBorder: InputBorder.none,
//                           focusedBorder: InputBorder.none,
//                           filled: false,
//                           contentPadding: EdgeInsets.zero,
//                           isDense: true,
//                         ),
//                         validator: (v) {
//                           if (v == null || v.isEmpty) return 'Enter an amount';
//                           final n = double.tryParse(v);
//                           if (n == null || n <= 0) {
//                             return 'Enter a valid amount';
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 16),
//               // Description
//               TextFormField(
//                 controller: _descController,
//                 textCapitalization: TextCapitalization.sentences,
//                 decoration: const InputDecoration(
//                   labelText: 'Description',
//                   prefixIcon: Icon(Icons.edit_rounded, size: 20),
//                 ),
//                 style: GoogleFonts.manrope(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 validator: (v) => (v == null || v.trim().isEmpty)
//                     ? 'Enter a description'
//                     : null,
//               ),
//               const SizedBox(height: 12),
//               // Category selector
//               Text(
//                 'Category',
//                 style: GoogleFonts.manrope(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w600,
//                   color: AppTheme.muted,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               SizedBox(
//                 height: 40,
//                 child: ListView.separated(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: _categories.length,
//                   separatorBuilder: (_, __) => const SizedBox(width: 8),
//                   itemBuilder: (_, i) {
//                     final cat = _categories[i];
//                     final isSelected = _selectedCategory == cat;
//                     final color =
//                         AppTheme.categoryColors[cat] ?? AppTheme.catOther;
//                     final icon =
//                         AppTheme.categoryIcons[cat] ?? Icons.more_horiz_rounded;
//                     return AnimatedContainer(
//                       duration: const Duration(milliseconds: 180),
//                       curve: Curves.easeOutCubic,
//                       decoration: BoxDecoration(
//                         color: isSelected ? color : AppTheme.surfaceVariant,
//                         borderRadius: BorderRadius.circular(100),
//                         border: Border.all(
//                           color: isSelected ? color : Colors.transparent,
//                           width: 1.5,
//                         ),
//                       ),
//                       child: Material(
//                         color: Colors.transparent,
//                         child: InkWell(
//                           borderRadius: BorderRadius.circular(100),
//                           onTap: () {
//                             // TODO: Replace with Riverpod/Bloc for production
//                             setState(() => _selectedCategory = cat);
//                           },
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 14),
//                             child: Row(
//                               children: [
//                                 Icon(
//                                   icon,
//                                   size: 14,
//                                   color: isSelected ? Colors.white : color,
//                                 ),
//                                 const SizedBox(width: 5),
//                                 Text(
//                                   cat,
//                                   style: GoogleFonts.manrope(
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.w600,
//                                     color: isSelected
//                                         ? Colors.white
//                                         : AppTheme.muted,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//               const SizedBox(height: 12),
//               // Date picker
//               InkWell(
//                 onTap: _pickDate,
//                 borderRadius: BorderRadius.circular(12),
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 14,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppTheme.surfaceVariant,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: const Color(0xFFDDE3EA),
//                       width: 1,
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.calendar_today_rounded,
//                         size: 18,
//                         color: AppTheme.primary,
//                       ),
//                       const SizedBox(width: 10),
//                       Text(
//                         '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}',
//                         style: GoogleFonts.manrope(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w500,
//                           color: const Color(0xFF1A2332),
//                         ),
//                       ),
//                       const Spacer(),
//                       const Icon(
//                         Icons.chevron_right_rounded,
//                         size: 18,
//                         color: AppTheme.muted,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               // Note
//               TextFormField(
//                 controller: _noteController,
//                 textCapitalization: TextCapitalization.sentences,
//                 decoration: const InputDecoration(
//                   labelText: 'Note (optional)',
//                   prefixIcon: Icon(Icons.notes_rounded, size: 20),
//                 ),
//                 style: GoogleFonts.manrope(fontSize: 14),
//               ),
//               const SizedBox(height: 24),
//               SizedBox(
//                 width: double.infinity,
//                 height: 52,
//                 child: FilledButton(
//                   onPressed: _isSubmitting ? null : _submit,
//                   style: FilledButton.styleFrom(
//                     backgroundColor: AppTheme.primary,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                   ),
//                   child: _isSubmitting
//                       ? const SizedBox(
//                           width: 22,
//                           height: 22,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2.5,
//                             color: Colors.white,
//                           ),
//                         )
//                       : Text(
//                           'Save Expense',
//                           style: GoogleFonts.manrope(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w700,
//                             color: Colors.white,
//                           ),
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../expenses_screen.dart';

class AddExpenseSheetWidget extends StatefulWidget {
  final String currencySymbol;
  final Future<bool?> Function(ExpenseModel) onAdd;

  const AddExpenseSheetWidget({
    super.key,
    required this.currencySymbol,
    required this.onAdd,
  });

  @override
  State<AddExpenseSheetWidget> createState() => _AddExpenseSheetWidgetState();
}

class _AddExpenseSheetWidgetState extends State<AddExpenseSheetWidget> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedCategory = 'Food';
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;
  String? _submitError;

  final List<String> _categories = [
    'Food',
    'Transport',
    'Shopping',
    'Health',
    'Entertainment',
    'Bills',
    'Other',
  ];

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final expense = ExpenseModel(
      id: 'e${DateTime.now().millisecondsSinceEpoch}',
      description: _descController.text.trim(),
      category: _selectedCategory,
      amount: double.parse(_amountController.text.trim()),
      date: _selectedDate,
      note: _noteController.text.trim(),
    );

    final saved = await widget.onAdd(expense);

    if (!mounted) return;

    if (saved == true) {
      Navigator.of(context, rootNavigator: true).pop();
      return;
    }

    if (saved == null) {
      setState(() {
        _isSubmitting = false;
      });
      return;
    }

    setState(() {
      _isSubmitting = false;
      _submitError = 'Expense could not be saved. Please try again.';
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: isTablet
          ? EdgeInsets.symmetric(
              horizontal: (MediaQuery.of(context).size.width - 500) / 2,
              vertical: 40,
            )
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: isTablet
            ? BorderRadius.circular(24)
            : const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomPadding),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.outline.withAlpha(128),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Add Expense',
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        widget.currencySymbol,
                        style: GoogleFonts.manrope(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'),
                            ),
                          ],
                          style: GoogleFonts.manrope(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                          decoration: InputDecoration(
                            hintText: '0.00',
                            hintStyle: GoogleFonts.manrope(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary.withAlpha(89),
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Enter an amount';
                            final n = double.tryParse(v);
                            if (n == null || n <= 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    prefixIcon: Icon(Icons.edit_rounded, size: 20),
                  ),
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter a description'
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  'Category',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.muted,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final cat = _categories[i];
                      final isSelected = _selectedCategory == cat;
                      final color =
                          AppTheme.categoryColors[cat] ?? AppTheme.catOther;
                      final icon =
                          AppTheme.categoryIcons[cat] ??
                          Icons.more_horiz_rounded;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          color: isSelected ? color : AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                            color: isSelected ? color : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(100),
                            onTap: () {
                              setState(() => _selectedCategory = cat);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 14,
                                    color: isSelected ? Colors.white : color,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    cat,
                                    style: GoogleFonts.manrope(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : AppTheme.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFDDE3EA),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF1A2332),
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppTheme.muted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    prefixIcon: Icon(Icons.notes_rounded, size: 20),
                  ),
                  style: GoogleFonts.manrope(fontSize: 14),
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      _submitError!,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Save Expense',
                            style: GoogleFonts.manrope(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
