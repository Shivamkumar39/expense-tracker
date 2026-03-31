import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import 'auth_screen.dart';
import '../expenses_screen/expenses_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _supabase = SupabaseService.instance;

  String? _lastValidatedUserId;
  Future<bool>? _validationFuture;

  Future<bool> _getValidationFuture(String userId) {
    if (_lastValidatedUserId != userId || _validationFuture == null) {
      _lastValidatedUserId = userId;
      _validationFuture = _validateAndLoad(userId);
    }
    return _validationFuture!;
  }

  Future<bool> _validateAndLoad(String userId) async {
    final isValid = await _supabase.isCurrentUserProfileValid();
    if (!isValid) {
      final currentUser = _supabase.currentUser;
      if (currentUser == null) return false;
      await _supabase.upsertUserProfile(
        userId: currentUser.id,
        email: currentUser.email ?? '',
      );
    }

    // Fetch live rates first so conversions are accurate.
    await _supabase.updateLiveCurrencyRates();

    // Load saved currency.
    final hadCurrency = await _supabase.loadUserCurrency();

    // New user: no currency stored yet → show the picker dialog after build.
    if (!hadCurrency) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showCurrencyPickerDialog();
      });
    }

    return true;
  }

  void _scheduleSignOut() {
    _lastValidatedUserId = null;
    _validationFuture = null;
    Future.microtask(() => _supabase.signOut());
  }

  // ── New-user currency picker ───────────────────────────────────────────────

  void _showCurrencyPickerDialog() {
    String selected = _supabase.currencyCode;

    showDialog<void>(
      context: context,
      barrierDismissible: false, // force a choice
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Choose your currency',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select the currency you want to use for tracking expenses.',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: AppTheme.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...SupabaseService.currencySymbols.entries.map(
                    (entry) => RadioListTile<String>(
                      value: entry.key,
                      groupValue: selected,
                      activeColor: AppTheme.primary,
                      title: Text(
                        '${entry.value}  ${entry.key}',
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selected = v);
                      },
                    ),
                  ),
                ],
              ),
              actions: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.of(dialogCtx).pop();
                    await _supabase.setUserCurrency(selected);
                    // Rebuild ExpensesScreen with the new currency.
                    if (mounted) setState(() {});
                  },
                  child: Text(
                    'Continue',
                    style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _supabase.authStateChanges,
      builder: (context, snap) {
        final session = snap.data?.session;

        if (session == null) {
          return const AuthScreen();
        }

        return FutureBuilder<bool>(
          future: _getValidationFuture(session.user.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError || snapshot.data != true) {
              _scheduleSignOut();
              return const AuthScreen();
            }

            return const ExpensesScreen();
          },
        );
      },
    );
  }
}
