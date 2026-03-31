import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../../routes/app_routes.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final _supabase = SupabaseService.instance;
  final _feedbackController = TextEditingController();

  bool _isLoading = true;
  bool _isSigningOut = false;
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    // Rebuild the currency row whenever currency changes.
    _supabase.currencyNotifier.addListener(_onCurrencyChanged);
    _loadProfile();
  }

  @override
  void dispose() {
    _supabase.currencyNotifier.removeListener(_onCurrencyChanged);
    _feedbackController.dispose();
    super.dispose();
  }

  void _onCurrencyChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadProfile() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final profile = await _supabase.getUserProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Currency picker ───────────────────────────────────────────────────────

  void _showChangeCurrencyDialog() {
    String selected = _supabase.currencyCode;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Text(
                'Change currency',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All amounts are stored in USD. Changing the display '
                    'currency converts them automatically — your data is safe.',
                    style: GoogleFonts.manrope(
                        fontSize: 13, color: AppTheme.muted),
                  ),
                  const SizedBox(height: 12),
                  ...SupabaseService.currencySymbols.entries.map(
                    (entry) => RadioListTile<String>(
                      value: entry.key,
                      groupValue: selected,
                      activeColor: AppTheme.primary,
                      title: Text(
                        '${entry.value}  ${entry.key}',
                        style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selected = v);
                      },
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    Navigator.of(dialogCtx).pop();
                    if (selected == _supabase.currencyCode) return;

                    // setUserCurrency updates currencyNotifier immediately
                    // → ExpensesScreen and ReportsScreen rebuild on the spot.
                    await _supabase.setUserCurrency(selected);

                    if (!mounted) return;
                    _showSnack('Currency changed to $selected');
                  },
                  child: Text(
                    'Save',
                    style:
                        GoogleFonts.manrope(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ── Sign-out ──────────────────────────────────────────────────────────────

  void _confirmSignOut() {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Sign out',
            style: GoogleFonts.manrope(fontWeight: FontWeight.w800)),
        content: Text('Are you sure you want to sign out?',
            style: GoogleFonts.manrope(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.of(dialogCtx).pop();
              await _doSignOut();
            },
            child: Text('Sign Out',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<void> _doSignOut() async {
    if (!mounted) return;
    setState(() => _isSigningOut = true);
    await _supabase.signOut();

    if (!mounted) return;
    setState(() => _isSigningOut = false);

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.initial,
      (route) => false,
    );
  }

  // ── Share / Feedback ──────────────────────────────────────────────────────

  void _shareApp() {
    const link = 'https://example.com/expance-tracker';
    Share.share(
      'Check out Expance Tracker for easy expense tracking!\n\n$link',
      subject: 'Expance Tracker',
    );
  }

  void _submitFeedback() {
    if (_feedbackController.text.trim().isEmpty) {
      _showSnack('Please enter your feedback first.');
      return;
    }
    _feedbackController.clear();
    _showSnack('Thank you! Your feedback has been noted.');
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: GoogleFonts.manrope(fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── Getters ───────────────────────────────────────────────────────────────

  String get _displayName {
    final name = _profile?['full_name'] as String?;
    return (name != null && name.isNotEmpty)
        ? name
        : _supabase.currentUser?.email ?? 'Your Account';
  }

  String get _displayEmail =>
      _profile?['email'] as String? ??
      _supabase.currentUser?.email ??
      'Not signed in';

  String get _displayId => _supabase.currentUserId ?? 'Unknown';

  String get _currentCurrencyLabel {
    final code = _supabase.currencyCode;
    final symbol = SupabaseService.currencySymbols[code] ?? '\$';
    return '$symbol  $code';
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTablet = MediaQuery.of(context).size.width >= 600;

    Widget body = RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _loadProfile,
      child: ListView(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // ── Header ────────────────────────────────────────────────────
          Text(
            'Your Account',
            style: GoogleFonts.manrope(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 14),

          // ── Profile card ──────────────────────────────────────────────
          _Card(
            child: _isLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _displayName,
                        style: GoogleFonts.manrope(
                            fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _displayEmail,
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'User ID: $_displayId',
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 24),

          // ── Currency ──────────────────────────────────────────────────
          _SectionTitle('Currency', theme),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Display currency',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.8),
                      ),
                    ),
                    // This rebuilds when currencyNotifier fires.
                    Text(
                      _currentCurrencyLabel,
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.currency_exchange_rounded,
                        size: 18),
                    label: const Text('Change Currency'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _showChangeCurrencyDialog,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Share ─────────────────────────────────────────────────────
          _SectionTitle('Share App', theme),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Invite your friends to use Expance Tracker.',
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Share with friends'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _shareApp,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Feedback ──────────────────────────────────────────────────
          _SectionTitle('Feedback', theme),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share your thoughts and suggestions.',
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _feedbackController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Write your feedback here...',
                    filled: true,
                    fillColor: AppTheme.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _submitFeedback,
                    child: const Text('Submit Feedback'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Sign Out ──────────────────────────────────────────────────
          _Card(
            child: SizedBox(
              width: double.infinity,
              child: _isSigningOut
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : OutlinedButton.icon(
                      icon: Icon(Icons.logout_rounded,
                          color: Colors.red.shade600),
                      label: Text(
                        'Sign Out',
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.w700,
                          color: Colors.red.shade600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side:
                            BorderSide(color: Colors.red.shade300),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _confirmSignOut,
                    ),
            ),
          ),

          isTablet
              ? const SizedBox(height: 120)
              : const SizedBox(height: 32),
        ],
      ),
    );

    if (isTablet) {
      body = Row(
        children: [
          AppNavigation(currentIndex: 2),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(child: body),
      bottomNavigationBar:
          isTablet ? null : const AppNavigation(currentIndex: 2),
    );
  }
}

// ─── Small helpers ────────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        color: AppTheme.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(padding: const EdgeInsets.all(18), child: child),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.theme);
  final String title;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: GoogleFonts.manrope(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
      );
}
