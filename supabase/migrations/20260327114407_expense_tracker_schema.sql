-- -- ============================================================
-- -- Expense Tracker Schema Migration
-- -- ============================================================

-- -- 1. CORE TABLES

-- -- User profiles (intermediary for auth.users)
-- CREATE TABLE IF NOT EXISTS public.user_profiles (
--     id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
--     email TEXT NOT NULL UNIQUE,
--     full_name TEXT NOT NULL DEFAULT '',
--     avatar_url TEXT DEFAULT '',
--     currency_code TEXT NOT NULL DEFAULT 'USD',
--     created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
--     updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
-- );

-- -- Expenses table
-- CREATE TABLE IF NOT EXISTS public.expenses (
--     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
--     user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
--     description TEXT NOT NULL,
--     category TEXT NOT NULL DEFAULT 'Other',
--     amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
--     expense_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
--     note TEXT DEFAULT '',
--     created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
--     updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
-- );

-- -- Budgets table (monthly budget per user)
-- CREATE TABLE IF NOT EXISTS public.budgets (
--     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
--     user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
--     month_year TEXT NOT NULL, -- Format: 'YYYY-MM'
--     amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
--     created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
--     updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
-- );

-- -- Unique budget per user per month
-- CREATE UNIQUE INDEX IF NOT EXISTS idx_budgets_user_month ON public.budgets (user_id, month_year);

-- -- 2. INDEXES
-- CREATE INDEX IF NOT EXISTS idx_expenses_user_id ON public.expenses(user_id);
-- CREATE INDEX IF NOT EXISTS idx_expenses_expense_date ON public.expenses(expense_date);
-- CREATE INDEX IF NOT EXISTS idx_expenses_category ON public.expenses(category);
-- CREATE INDEX IF NOT EXISTS idx_budgets_user_id ON public.budgets(user_id);
-- CREATE INDEX IF NOT EXISTS idx_user_profiles_id ON public.user_profiles(id);

-- -- 3. FUNCTIONS

-- -- Auto-update updated_at timestamp
-- CREATE OR REPLACE FUNCTION public.handle_updated_at()
-- RETURNS TRIGGER
-- LANGUAGE plpgsql
-- AS $$
-- BEGIN
--     NEW.updated_at = CURRENT_TIMESTAMP;
--     RETURN NEW;
-- END;
-- $$;

-- -- Handle new auth user → create user_profile automatically
-- CREATE OR REPLACE FUNCTION public.handle_new_user()
-- RETURNS TRIGGER
-- LANGUAGE plpgsql
-- SECURITY DEFINER
-- AS $$
-- BEGIN
--     INSERT INTO public.user_profiles (id, email, full_name, avatar_url)
--     VALUES (
--         NEW.id,
--         NEW.email,
--         COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
--         COALESCE(NEW.raw_user_meta_data->>'avatar_url', '')
--     )
--     ON CONFLICT (id) DO NOTHING;
--     RETURN NEW;
-- END;
-- $$;

-- -- 4. ENABLE RLS
-- ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.budgets ENABLE ROW LEVEL SECURITY;

-- -- 5. RLS POLICIES

-- -- user_profiles: users manage their own profile
-- DROP POLICY IF EXISTS "users_manage_own_user_profiles" ON public.user_profiles;
-- CREATE POLICY "users_manage_own_user_profiles"
-- ON public.user_profiles
-- FOR ALL
-- TO authenticated
-- USING (id = auth.uid())
-- WITH CHECK (id = auth.uid());

-- -- expenses: users manage their own expenses
-- DROP POLICY IF EXISTS "users_manage_own_expenses" ON public.expenses;
-- CREATE POLICY "users_manage_own_expenses"
-- ON public.expenses
-- FOR ALL
-- TO authenticated
-- USING (user_id = auth.uid())
-- WITH CHECK (user_id = auth.uid());

-- -- budgets: users manage their own budgets
-- DROP POLICY IF EXISTS "users_manage_own_budgets" ON public.budgets;
-- CREATE POLICY "users_manage_own_budgets"
-- ON public.budgets
-- FOR ALL
-- TO authenticated
-- USING (user_id = auth.uid())
-- WITH CHECK (user_id = auth.uid());

-- -- 6. TRIGGERS

-- -- updated_at triggers
-- DROP TRIGGER IF EXISTS set_updated_at_user_profiles ON public.user_profiles;
-- CREATE TRIGGER set_updated_at_user_profiles
--     BEFORE UPDATE ON public.user_profiles
--     FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- DROP TRIGGER IF EXISTS set_updated_at_expenses ON public.expenses;
-- CREATE TRIGGER set_updated_at_expenses
--     BEFORE UPDATE ON public.expenses
--     FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- DROP TRIGGER IF EXISTS set_updated_at_budgets ON public.budgets;
-- CREATE TRIGGER set_updated_at_budgets
--     BEFORE UPDATE ON public.budgets
--     FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- -- Auth user creation trigger
-- DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
-- CREATE TRIGGER on_auth_user_created
--     AFTER INSERT ON auth.users
--     FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- -- 7. MOCK DATA (demo user + sample expenses)
-- DO $$
-- DECLARE
--     demo_uuid UUID := gen_random_uuid();
-- BEGIN
--     -- Create demo auth user
--     INSERT INTO auth.users (
--         id, instance_id, aud, role, email, encrypted_password, email_confirmed_at,
--         created_at, updated_at, raw_user_meta_data, raw_app_meta_data,
--         is_sso_user, is_anonymous, confirmation_token, confirmation_sent_at,
--         recovery_token, recovery_sent_at, email_change_token_new, email_change,
--         email_change_sent_at, email_change_token_current, email_change_confirm_status,
--         reauthentication_token, reauthentication_sent_at, phone, phone_change,
--         phone_change_token, phone_change_sent_at
--     ) VALUES (
--         demo_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
--         'demo@expensetracker.com', crypt('demo1234', gen_salt('bf', 10)), now(), now(), now(),
--         jsonb_build_object('full_name', 'Demo User'),
--         jsonb_build_object('provider', 'email', 'providers', ARRAY['email']::TEXT[]),
--         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null
--     )
--     ON CONFLICT (id) DO NOTHING;

--     -- Insert sample expenses for demo user (March 2026)
--     INSERT INTO public.expenses (id, user_id, description, category, amount, expense_date, note) VALUES
--         (gen_random_uuid(), demo_uuid, 'Breakfast at Blue Bottle', 'Food', 12.50, '2026-03-27T08:10:00Z', 'Latte + croissant'),
--         (gen_random_uuid(), demo_uuid, 'Uber to downtown', 'Transport', 9.75, '2026-03-27T09:05:00Z', ''),
--         (gen_random_uuid(), demo_uuid, 'Lunch at Chipotle', 'Food', 14.30, '2026-03-27T12:45:00Z', 'Bowl + guac'),
--         (gen_random_uuid(), demo_uuid, 'Spotify Premium', 'Entertainment', 10.99, '2026-03-27T07:00:00Z', 'Monthly subscription'),
--         (gen_random_uuid(), demo_uuid, 'Trader Joes groceries', 'Shopping', 67.42, '2026-03-26T18:20:00Z', 'Weekly groceries'),
--         (gen_random_uuid(), demo_uuid, 'Metro card top-up', 'Transport', 33.00, '2026-03-26T08:00:00Z', ''),
--         (gen_random_uuid(), demo_uuid, 'Dinner at Nobu', 'Food', 88.00, '2026-03-26T20:30:00Z', 'Anniversary dinner'),
--         (gen_random_uuid(), demo_uuid, 'Electric bill March', 'Bills', 124.55, '2026-03-25T10:00:00Z', 'Con Edison'),
--         (gen_random_uuid(), demo_uuid, 'Gym membership', 'Health', 45.00, '2026-03-25T06:30:00Z', 'Equinox monthly'),
--         (gen_random_uuid(), demo_uuid, 'Amazon desk lamp', 'Shopping', 29.99, '2026-03-24T14:15:00Z', 'Work from home setup'),
--         (gen_random_uuid(), demo_uuid, 'Coffee at Starbucks', 'Food', 6.75, '2026-03-24T07:50:00Z', ''),
--         (gen_random_uuid(), demo_uuid, 'Netflix', 'Entertainment', 15.49, '2026-03-23T00:00:00Z', 'Monthly subscription'),
--         (gen_random_uuid(), demo_uuid, 'Pharmacy vitamins', 'Health', 22.80, '2026-03-23T16:00:00Z', 'Vitamin D + Omega 3'),
--         (gen_random_uuid(), demo_uuid, 'Gas station fill-up', 'Transport', 54.20, '2026-03-22T11:30:00Z', ''),
--         (gen_random_uuid(), demo_uuid, 'Internet bill March', 'Bills', 79.99, '2026-03-21T09:00:00Z', 'Comcast')
--     ON CONFLICT (id) DO NOTHING;

--     -- Insert default monthly budget for demo user
--     INSERT INTO public.budgets (user_id, month_year, amount)
--     VALUES (demo_uuid, '2026-03', 2000.00)
--     ON CONFLICT (user_id, month_year) DO NOTHING;

-- EXCEPTION
--     WHEN OTHERS THEN
--         RAISE NOTICE 'Mock data insertion failed: %', SQLERRM;
-- END $$;
  Future<bool> ensureDebugDemoSession() async {
    if (currentUser != null) return true;
    if (!kDebugMode) return false;

    try {
      await signIn(
        email: 'demo@expensetracker.com',
        password: 'demo1234',
      );
      return currentUser != null;
    } catch (e) {
      debugPrint('ensureDebugDemoSession error: $e');
      return false;
    }
  }

  Future<void> ensureCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) return;

    final email = user.email ?? 'demo@expensetracker.com';
    final fullName =
        (user.userMetadata?['full_name'] ?? email.split('@').first).toString();
    final avatarUrl = (user.userMetadata?['avatar_url'] ?? '').toString();

    try {
      await client.from('user_profiles').upsert({
        'id': user.id,
        'email': email,
        'full_name': fullName,
        'avatar_url': avatarUrl,
      });
    } catch (e) {
      debugPrint('ensureCurrentUserProfile error: $e');
    }
  }

  Future<String?> _ensureUserId() async {
    if (currentUser == null) {
      await ensureDebugDemoSession();
    }
    await ensureCurrentUserProfile();
    return currentUserId;
  }

  // ─── User Profile ────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getUserProfile() async {
    final uid = await _ensureUserId();
    if (uid == null) return null;
    try {
      final response = await client
          .from('user_profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint('getUserProfile error: $e');
      return null;
    }
  }

  Future<void> upsertUserProfile({
    required String email,
    String? fullName,
    String? avatarUrl,
  }) async {
    final uid = await _ensureUserId();
    if (uid == null) return;
    try {
      await client.from('user_profiles').upsert({
        'id': uid,
        'email': email,
        if (fullName != null) 'full_name': fullName,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      });
    } catch (e) {
      debugPrint('upsertUserProfile error: $e');
    }
  }

  // ─── Expenses ────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchExpenses() async {
    final uid = await _ensureUserId();
    if (uid == null) return [];
    try {
      final response = await client
          .from('expenses')
          .select()
          .eq('user_id', uid)
          .order('expense_date', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('fetchExpenses error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchExpensesByDateRange({
    required DateTime from,
    required DateTime to,
  }) async {
    final uid = await _ensureUserId();
    if (uid == null) return [];
    try {
      final response = await client
          .from('expenses')
          .select()
          .eq('user_id', uid)
          .gte('expense_date', from.toIso8601String())
          .lte('expense_date', to.toIso8601String())
          .order('expense_date', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('fetchExpensesByDateRange error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> addExpense({
    required String description,
    required String category,
    required double amount,
    required DateTime expenseDate,
    String note = '',
  }) async {
    final uid = await _ensureUserId();
    if (uid == null) {
      debugPrint('addExpense aborted: no authenticated user');
      return null;
    }
    try {
      final response = await client
          .from('expenses')
          .insert({
            'user_id': uid,
            'description': description,
            'category': category,
            'amount': amount,
            'expense_date': expenseDate.toIso8601String(),
            'note': note,
          })
          .select()
          .single();
      return response;
    } catch (e) {
      debugPrint('addExpense error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> updateExpense({
    required String id,
    String? description,
    String? category,
    double? amount,
    DateTime? expenseDate,
    String? note,
  }) async {
    final uid = await _ensureUserId();
    if (uid == null) return null;
    try {
      final updates = <String, dynamic>{};
      if (description != null) updates['description'] = description;
      if (category != null) updates['category'] = category;
      if (amount != null) updates['amount'] = amount;
      if (expenseDate != null) {
        updates['expense_date'] = expenseDate.toIso8601String();
      }
      if (note != null) updates['note'] = note;

      final response = await client
          .from('expenses')
          .update(updates)
          .eq('id', id)
          .eq('user_id', uid)
          .select()
          .single();
      return response;
    } catch (e) {
      debugPrint('updateExpense error: $e');
      return null;
    }
  }

  Future<bool> deleteExpense(String id) async {
    final uid = await _ensureUserId();
    if (uid == null) return false;
    try {
      await client.from('expenses').delete().eq('id', id).eq('user_id', uid);
      return true;
    } catch (e) {
      debugPrint('deleteExpense error: $e');
      return false;
    }
  }

  // ─── Budgets ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> fetchBudget(String monthYear) async {
    final uid = await _ensureUserId();
    if (uid == null) return null;
    try {
      final response = await client
          .from('budgets')
          .select()
          .eq('user_id', uid)
          .eq('month_year', monthYear)
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint('fetchBudget error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> upsertBudget({
    required String monthYear,
    required double amount,
  }) async {
    final uid = await _ensureUserId();
    if (uid == null) return null;
    try {
      final response = await client
          .from('budgets')
          .upsert({'user_id': uid, 'month_year': monthYear, 'amount': amount})
          .select()
          .single();
      return response;
    } catch (e) {
      debugPrint('upsertBudget error: $e');
      return null;
    }
  }

  // ─── Real-time subscriptions ─────────────────────────────────────────────────

  RealtimeChannel subscribeToExpenses({
    required void Function(Map<String, dynamic> newRecord) onInsert,
    required void Function(Map<String, dynamic> newRecord) onUpdate,
    required void Function(Map<String, dynamic> oldRecord) onDelete,
  }) {
    final uid = currentUserId ?? '';
    final channel = client
        .channel('expenses_realtime_$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'expenses',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (payload) => onInsert(payload.newRecord),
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
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'expenses',
          callback: (payload) => onDelete(payload.oldRecord),
        )
        .subscribe();
    return channel;
  }

  RealtimeChannel subscribeToBudgets({
    required void Function(Map<String, dynamic> record) onChange,
  }) {
    final uid = currentUserId ?? '';
    final channel = client
        .channel('budgets_realtime_$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'budgets',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (payload) => onChange(
            payload.newRecord.isNotEmpty
                ? payload.newRecord
                : payload.oldRecord,
          ),
        )
        .subscribe();
    return channel;
  }

  Future<void> unsubscribe(RealtimeChannel channel) async {
    await channel.unsubscribe();
  }
}
