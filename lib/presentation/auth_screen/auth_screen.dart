import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _supabase = SupabaseService.instance;

  bool _isLogin = true;
  bool _isLoading = false;
  bool _hidePassword = true;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _clearMessages();
    });

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    final fullName = _nameController.text.trim();

    try {
      if (_isLogin) {
        // ── Sign In ──────────────────────────────────────────────────────────
        final response =
            await _supabase.signIn(email: email, password: password);

        if (response.user == null || response.session == null) {
          setState(() {
            _errorMessage =
                'Unable to sign in. Please confirm your email or check your credentials.';
          });
          return;
        }

        await _supabase.ensureUserProfileExists(
          userId: response.user!.id,
          email: email,
          fullName: fullName.isEmpty ? null : fullName,
        );
        await _supabase.loadUserCurrency();

        // AuthGate will navigate automatically via stream.
      } else {
        // ── Sign Up ──────────────────────────────────────────────────────────
        final response = await _supabase.signUp(
          email: email,
          password: password,
          fullName: fullName.isEmpty ? null : fullName,
        );

        if (response.user == null) {
          setState(() {
            _errorMessage =
                'Sign up failed. Please try again with a different email.';
          });
          return;
        }

        await _supabase.upsertUserProfile(
          userId: response.user!.id,
          email: email,
          fullName: fullName.isEmpty ? null : fullName,
        );

        if (response.session == null) {
          setState(() {
            _successMessage =
                'Account created! Please check your email to confirm, then sign in.';
            _isLogin = true;
            _passwordController.clear();
          });
          return;
        }

        await _supabase.loadUserCurrency();
        // AuthGate stream fires automatically.
      }
    } on Exception catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _errorMessage = _friendlyError(msg);
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithDemo() async {
    setState(() {
      _isLoading = true;
      _clearMessages();
    });

    try {
      final response = await _supabase.signIn(
        email: 'demo@expensetracker.com',
        password: 'demo1234',
      );

      if (response.user == null || response.session == null) {
        setState(() {
          _errorMessage = 'Demo login failed. Please try again later.';
        });
        return;
      }

      await _supabase.ensureUserProfileExists(
        userId: response.user!.id,
        email: response.user!.email ?? 'demo@expensetracker.com',
      );
      await _supabase.loadUserCurrency();
      // AuthGate stream handles navigation.
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        final msg = e.toString().replaceFirst('Exception: ', '');
        _errorMessage = 'Demo login failed: ${_friendlyError(msg)}';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Convert raw Supabase/auth error strings into user-friendly messages.
  String _friendlyError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login') || lower.contains('invalid credentials')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (lower.contains('already registered') || lower.contains('already exists')) {
      return 'An account already exists for this email. Please sign in instead.';
    }
    if (lower.contains('network') || lower.contains('socket')) {
      return 'Network error. Please check your connection and try again.';
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(16),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Header ───────────────────────────────────────────
                      Text(
                        _isLogin ? 'Welcome back' : 'Create account',
                        style: GoogleFonts.manrope(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isLogin
                            ? 'Sign in to save and manage your expenses.'
                            : 'Sign up to start tracking your expenses.',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.muted,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Full Name (sign-up only) ──────────────────────────
                      if (!_isLogin) ...[
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_rounded),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Enter your full name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                      ],

                      // ── Email ────────────────────────────────────────────
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Enter your email';
                          }
                          if (!v.contains('@') || !v.contains('.')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // ── Password ─────────────────────────────────────────
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _hidePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_rounded),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(
                                  () => _hidePassword = !_hidePassword);
                            },
                            icon: Icon(
                              _hidePassword
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Enter your password';
                          }
                          if (v.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),

                      // ── Error message ────────────────────────────────────
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        _MessageBanner(
                          message: _errorMessage!,
                          isError: true,
                        ),
                      ],

                      // ── Success message ──────────────────────────────────
                      if (_successMessage != null) ...[
                        const SizedBox(height: 16),
                        _MessageBanner(
                          message: _successMessage!,
                          isError: false,
                        ),
                      ],

                      const SizedBox(height: 20),

                      // ── Primary action button ────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: _isLoading ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _isLogin ? 'Sign In' : 'Sign Up',
                                  style: GoogleFonts.manrope(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ── Demo account ─────────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : _loginWithDemo,
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Use Demo Account'),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ── Toggle sign-in / sign-up ─────────────────────────
                      Center(
                        child: TextButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  setState(() {
                                    _isLogin = !_isLogin;
                                    _clearMessages();
                                    _nameController.clear();
                                  });
                                },
                          child: Text(
                            _isLogin
                                ? "Don't have an account? Sign Up"
                                : 'Already have an account? Sign In',
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Helper widget ────────────────────────────────────────────────────────────

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isError ? Colors.red.shade50 : Colors.green.shade50;
    final borderColor =
        isError ? Colors.red.shade200 : Colors.green.shade300;
    final textColor =
        isError ? Colors.red.shade700 : Colors.green.shade800;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        message,
        style: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
