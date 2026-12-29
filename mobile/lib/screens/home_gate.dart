import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../services/profile_service.dart';
import '../services/api_client.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'tab_shell.dart';

/// Not a visible screen. Decides where to send the user after a successful
/// login or OTP verification:
///
///   GET /profile
///     → 404  : no profile yet  → Profile screen
///     → 200  : profile exists  → Phase 6 home (placeholder HomeScreen for now)
///     → 401  : invalid/expired token → logout & Login screen
///
/// Phase 5 logic: this is the real routing gate. We do the network call here
/// so that if the user closed the app mid-onboarding we still recover to
/// the right step.
class HomeGate extends StatefulWidget {
  static const routeName = '/home-gate';
  const HomeGate({super.key});

  @override
  State<HomeGate> createState() => _HomeGateState();
}

class _HomeGateState extends State<HomeGate> {
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Run after first frame so Navigator is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  Future<void> _route() async {
    if (mounted && _errorMessage != null) {
      setState(() => _errorMessage = null);
    }

    final appState = context.read<AppState>();
    final service = ProfileService(appState.apiClient);

    try {
      await service.getProfile(); // 200 → profile exists
      // Profile complete → 3-tab shell
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, TabShell.routeName);
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        // No profile yet → create profile
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, ProfileScreen.routeName);
      } else if (e.statusCode == 401) {
        // Stored token is expired or invalid → clear session and re-login
        await appState.logout();
        if (!mounted) return;
        _showError('Session expired. Please log in again.');
        Navigator.pushReplacementNamed(context, LoginScreen.routeName);
      } else {
        if (!mounted) return;
        setState(() => _errorMessage = e.message);
        _showError(e.message);
      }
    } catch (_) {
      if (!mounted) return;
      const msg = 'Network error. Please try again.';
      setState(() => _errorMessage = msg);
      _showError(msg);
    }
  }

  Future<void> _backToLogin() async {
    await context.read<AppState>().logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = _errorMessage;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: error == null
            ? const CircularProgressIndicator(color: AppColors.primary)
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _route,
                      child: const Text('Retry'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _backToLogin,
                      child: const Text('Back to Login'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
