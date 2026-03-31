import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();

  SupabaseService._();

  // ─── Environment config ───────────────────────────────────────────────────

  static String debugDemoEmail = '';
  static String debugDemoPassword = '';

  // ─── Init ─────────────────────────────────────────────────────────────────

  static Future<void> initialize({
    required String supabaseUrl,
    required String supabaseAnonKey,
    String debugDemoEmail = '',
    String debugDemoPassword = '',
  }) async {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw Exception(
        'SUPABASE_URL and SUPABASE_ANON_KEY must not be empty.',
      );
    }
    SupabaseService.debugDemoEmail = debugDemoEmail;
    SupabaseService.debugDemoPassword = debugDemoPassword;
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  SupabaseClient get client => Supabase.instance.client;

  static const Map<String, String> currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'INR': '₹',
    'JPY': '¥',
  };

  // Fallback rates: 1 USD = X <currency>. Updated from API when online.
  final Map<String, double> _rates = {
    'USD': 1.0,
    'EUR': 0.93,
    'GBP': 0.79,
    'INR': 83.5,
    'JPY': 149.5,
  };

  // ── Reactive currency notifier ────────────────────────────────────────────
  // Any widget that wraps itself in a ValueListenableBuilder on this notifier
  // will automatically rebuild when the currency changes — no manual setState.
  final ValueNotifier<String> currencyNotifier = ValueNotifier<String>('USD');

  bool _hasStoredCurrency = false;
  bool get hasStoredCurrency => _hasStoredCurrency;

  bool _profileCurrencyColumnAvailable = true;

  String get currencyCode => currencyNotifier.value;
  String get currencySymbol => currencySymbols[currencyCode] ?? '\$';

  String? _normalizeCurrencyCode(dynamic value) {
    if (value == null) return null;
    final code = value.toString().toUpperCase().trim();
    return currencySymbols.containsKey(code) ? code : null;
  }

  String? _currencyFromAuthMetadata() {
    final metadata = currentUser?.userMetadata;
    if (metadata is Map<String, dynamic>) {
      return _normalizeCurrencyCode(metadata['currency_code']);
    }
    return null;
  }

  bool _isMissingCurrencyCodeColumnError(Object e) {
    final message = e.toString().toLowerCase();
    return message.contains('currency_code') &&
        message.contains('user_profiles');
  }

  Future<bool> _saveCurrencyToAuthMetadata(String code) async {
    try {
      await client.auth
          .updateUser(UserAttributes(data: {'currency_code': code}));
      return true;
    } catch (e) {
      debugPrint('saveCurrencyToAuthMetadata error: $e');
      return false;
    }
  }

  // ── Conversion ────────────────────────────────────────────────────────────

  /// Store expense values as the user-selected currency and preserve
  /// the exact entered amount. This avoids rounding drift when saving
  /// against a USD base value with 2 decimal precision.
  double toBaseAmount(double amount, String fromCode) {
    return amount;
  }

  /// Stored amount is already in the selected currency and can be displayed
  /// directly without conversion.
  double fromBaseAmount(double usd, String toCode) {
    return usd;
  }

  // Legacy aliases — existing call-sites keep compiling.
  double convertToBaseAmount(double amount, String fromCode) =>
      toBaseAmount(amount, fromCode);
  double convertFromBaseAmount(double usd, String toCode) =>
      fromBaseAmount(usd, toCode);

  // ── Persistence ───────────────────────────────────────────────────────────

  /// Load currency from the user's profile row.
  /// Returns `true` if a saved currency was found.
  Future<bool> loadUserCurrency() async {
    final profile = await getUserProfile();
    _hasStoredCurrency = false;

    final storedFromProfile = _normalizeCurrencyCode(profile?['currency_code']);
    final storedFromMetadata = _currencyFromAuthMetadata();
    final storedCurrency = storedFromProfile ?? storedFromMetadata;

    if (storedCurrency != null) {
      currencyNotifier.value = storedCurrency;
      _hasStoredCurrency = true;

      if (_profileCurrencyColumnAvailable &&
          storedFromProfile == null &&
          profile != null) {
        await upsertUserProfile(
          userId: currentUserId,
          email: currentUser?.email ?? '',
          currencyCode: storedCurrency,
        );
      }

      return true;
    }
    return false;
  }

  /// Save [code] to the user's profile and refresh live rates.
  /// Calling this updates [currencyNotifier] → every listening widget rebuilds.
  Future<void> setUserCurrency(String code) async {
    final normalizedCode = _normalizeCurrencyCode(code);
    if (normalizedCode == null) return;

    final uid = currentUserId;
    if (uid == null) return;

    var saved = false;
    if (_profileCurrencyColumnAvailable) {
      try {
        await client.from('user_profiles').upsert({
          'id': uid,
          'currency_code': normalizedCode,
          if (currentUser?.email != null) 'email': currentUser!.email,
        });
        saved = true;
      } catch (e) {
        debugPrint('setUserCurrency user_profiles error: $e');
        if (_isMissingCurrencyCodeColumnError(e)) {
          _profileCurrencyColumnAvailable = false;
        }
      }
    }

    if (!saved) {
      saved = await _saveCurrencyToAuthMetadata(normalizedCode);
    }

    currencyNotifier.value = normalizedCode;
    _hasStoredCurrency = saved;
    await updateLiveCurrencyRates();
  }

  /// Reset all currency state to USD defaults.
  /// Must be called on sign-out so the next login starts clean.
  void resetCurrency() {
    currencyNotifier.value = 'USD';
    _hasStoredCurrency = false;
  }

  /// Pull live rates from exchangerate.host (base = USD).
  Future<void> updateLiveCurrencyRates({String base = 'USD'}) async {
    final symbols = currencySymbols.keys.where((c) => c != base).join(',');
    final uri = Uri.parse(
      'https://api.exchangerate.host/latest?base=$base&symbols=$symbols',
    );
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return;

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final rates = payload['rates'] as Map<String, dynamic>?;
      if (rates == null) return;

      for (final entry in rates.entries) {
        final rate = (entry.value as num).toDouble();
        if (rate > 0) _rates[entry.key] = rate;
      }
      _rates[base] = 1.0;

      // Re-notify so any open widget picks up the fresh conversion.
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      currencyNotifier.notifyListeners();
    } catch (e) {
      debugPrint('updateLiveCurrencyRates error: $e');
    }
  }

  // ─── Auth ─────────────────────────────────────────────────────────────────

  User? get currentUser => client.auth.currentUser;
  String? get currentUserId => currentUser?.id;
  bool get isAuthenticated => currentUser != null;
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  Future<bool> isEmailRegisteredInProfiles(String email) async {
    try {
      final response = await client
          .from('user_profiles')
          .select('id')
          .eq('email', email.toLowerCase())
          .maybeSingle();
      return response != null;
    } catch (e) {
      debugPrint('isEmailRegisteredInProfiles error: $e');
      return false;
    }
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) =>
      client.auth.signUp(
        email: email,
        password: password,
        data: fullName != null ? {'full_name': fullName} : null,
      );

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) =>
      client.auth.signInWithPassword(email: email, password: password);

  /// Sign out and wipe all per-user state so the next user starts fresh.
  Future<void> signOut() async {
    resetCurrency(); // must come before signOut clears the user
    await client.auth.signOut();
  }

  Future<bool> ensureDebugDemoSession() async {
    if (isAuthenticated) return true;
    if (debugDemoEmail.isEmpty || debugDemoPassword.isEmpty) return false;
    try {
      final r =
          await signIn(email: debugDemoEmail, password: debugDemoPassword);
      if (r.session != null) return true;
      final r2 =
          await signUp(email: debugDemoEmail, password: debugDemoPassword);
      return r2.session != null;
    } catch (e) {
      debugPrint('ensureDebugDemoSession error: $e');
      return false;
    }
  }

  // ─── User Profile ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getUserProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;
    try {
      return await client
          .from('user_profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();
    } catch (e) {
      debugPrint('getUserProfile error: $e');
      return null;
    }
  }

  Future<bool> isCurrentUserProfileValid() async {
    final user = currentUser;
    if (user == null || user.email == null) return false;
    final profile = await getUserProfile();
    if (profile == null) return false;
    return profile['id'] == user.id &&
        (profile['email'] as String?)?.toLowerCase() ==
            user.email!.toLowerCase();
  }

  Future<void> upsertUserProfile({
    required String email,
    String? userId,
    String? fullName,
    String? avatarUrl,
    String? currencyCode,
  }) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return;
    final normalizedCurrency =
        _normalizeCurrencyCode(currencyCode) ?? _currencyFromAuthMetadata();

    try {
      await client.from('user_profiles').upsert({
        'id': uid,
        'email': email.toLowerCase(),
        if (fullName != null) 'full_name': fullName,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        if (normalizedCurrency != null) 'currency_code': normalizedCurrency,
      });
    } catch (e) {
      debugPrint('upsertUserProfile error: $e');
      if (_isMissingCurrencyCodeColumnError(e)) {
        _profileCurrencyColumnAvailable = false;
      }
    }
  }

  Future<void> ensureUserProfileExists({
    required String userId,
    required String email,
    String? fullName,
    String? avatarUrl,
    String? currencyCode,
  }) async {
    if (userId.isEmpty || email.isEmpty) return;
    final normalizedCurrency =
        _normalizeCurrencyCode(currencyCode) ?? _currencyFromAuthMetadata();

    try {
      await client.from('user_profiles').upsert({
        'id': userId,
        'email': email.toLowerCase(),
        if (fullName != null) 'full_name': fullName,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        if (normalizedCurrency != null) 'currency_code': normalizedCurrency,
      });
    } catch (e) {
      debugPrint('ensureUserProfileExists error: $e');
    }
  }

  // ─── Expenses ─────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchExpenses() async {
    final uid = currentUserId;
    if (uid == null) return [];
    try {
      return List<Map<String, dynamic>>.from(
        await client
            .from('expenses')
            .select()
            .eq('user_id', uid)
            .order('expense_date', ascending: false),
      );
    } catch (e) {
      debugPrint('fetchExpenses error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchExpensesByDateRange({
    required DateTime from,
    required DateTime to,
  }) async {
    final uid = currentUserId;
    if (uid == null) return [];
    try {
      return List<Map<String, dynamic>>.from(
        await client
            .from('expenses')
            .select()
            .eq('user_id', uid)
            .gte('expense_date', from.toUtc().toIso8601String())
            .lte('expense_date', to.toUtc().toIso8601String())
            .order('expense_date', ascending: false),
      );
    } catch (e) {
      debugPrint('fetchExpensesByDateRange error: $e');
      return [];
    }
  }

  /// [amount] must already be in USD (call toBaseAmount first).
  // Future<Map<String, dynamic>?> addExpense({
  //   required String description,
  //   required String category,
  //   required double amount,
  //   required DateTime expenseDate,
  //   String note = '',
  // }) async {
  //   final uid = currentUserId;
  //   if (uid == null) return null;
  //   try {
  //     final response = await client
  //         .from('expenses')
  //         .insert({
  //           'user_id': uid,
  //           'description': description,
  //           'category': category,
  //           'amount': amount,
  //           'expense_date': expenseDate.toIso8601String(),
  //           'note': note,
  //         })
  //         .select();

  //     if (response is List && response.isNotEmpty) {
  //       return Map<String, dynamic>.from(response.first as Map);
  //     }
  //     if (response is Map) {
  //       return Map<String, dynamic>.from(response);
  //     }
  //     return null;
  //   } catch (e) {
  //     debugPrint('addExpense error: $e');
  //     return null;
  //   }
  // }

  Future<Map<String, dynamic>?> addExpense({
    required String description,
    required String category,
    required double amount,
    required DateTime expenseDate,
    String note = '',
  }) async {
    final uid = currentUserId;
    if (uid == null) return null;

    try {
      final response = await client
          .from('expenses')
          .insert({
            'user_id': uid,
            'description': description,
            'category': category,
            'amount': amount,
            'expense_date': expenseDate.toUtc().toIso8601String(),
            'note': note,
          })
          .select();

      if (response == null) return null;
      if (response is List && response.isNotEmpty) {
        final first = response.first;
        if (first is Map) {
          return Map<String, dynamic>.from(first);
        }
      }
      if (response is Map) {
        return Map<String, dynamic>.from(response as Map);
      }
      return null;
    } catch (e) {
      debugPrint('addExpense error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> updateExpense({
    required String id,
    String? description,
    String? category,
    double? amount, // USD base
    DateTime? expenseDate,
    String? note,
  }) async {
    final uid = currentUserId;
    if (uid == null) return null;
    try {
      return await client
          .from('expenses')
          .update({
            if (description != null) 'description': description,
            if (category != null) 'category': category,
            if (amount != null) 'amount': amount,
            if (expenseDate != null)
              'expense_date': expenseDate.toUtc().toIso8601String(),
            if (note != null) 'note': note,
          })
          .eq('id', id)
          .eq('user_id', uid)
          .select()
          .single();
    } catch (e) {
      debugPrint('updateExpense error: $e');
      return null;
    }
  }

  Future<bool> deleteExpense(String id) async {
    final uid = currentUserId;
    if (uid == null) return false;
    try {
      await client.from('expenses').delete().eq('id', id).eq('user_id', uid);
      return true;
    } catch (e) {
      debugPrint('deleteExpense error: $e');
      return false;
    }
  }

  // ─── Budgets ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> fetchBudget(String monthYear) async {
    final uid = currentUserId;
    if (uid == null) return null;
    try {
      return await client
          .from('budgets')
          .select()
          .eq('user_id', uid)
          .eq('month_year', monthYear)
          .maybeSingle();
    } catch (e) {
      debugPrint('fetchBudget error: $e');
      return null;
    }
  }

  /// [amount] must be in USD base.
  Future<Map<String, dynamic>?> upsertBudget({
    required String monthYear,
    required double amount,
  }) async {
    final uid = currentUserId;
    if (uid == null) return null;
    try {
      return await client
          .from('budgets')
          .upsert(
            {'user_id': uid, 'month_year': monthYear, 'amount': amount},
            onConflict: 'user_id,month_year',
          )
          .select()
          .single();
    } catch (e) {
      debugPrint('upsertBudget error: $e');
      return null;
    }
  }

  // ─── Realtime ─────────────────────────────────────────────────────────────

  RealtimeChannel subscribeToExpenses({
    required void Function(Map<String, dynamic>) onInsert,
    required void Function(Map<String, dynamic>) onUpdate,
    required void Function(Map<String, dynamic>) onDelete,
  }) {
    final uid = currentUserId ?? '';
    return client
        .channel('expenses_rt_$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'expenses',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (p) => onInsert(p.newRecord),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'expenses',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (p) => onUpdate(p.newRecord),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'expenses',
          callback: (p) => onDelete(p.oldRecord),
        )
        .subscribe();
  }

  RealtimeChannel subscribeToBudgets({
    required void Function(Map<String, dynamic>) onChange,
  }) {
    final uid = currentUserId ?? '';
    return client
        .channel('budgets_rt_$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'budgets',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (p) =>
              onChange(p.newRecord.isNotEmpty ? p.newRecord : p.oldRecord),
        )
        .subscribe();
  }

  Future<void> unsubscribe(RealtimeChannel channel) async {
    await channel.unsubscribe();
  }
}
