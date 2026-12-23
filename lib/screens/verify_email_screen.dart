import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_helpers.dart';
import '../services/auth_service.dart';
import '../widgets/language_button.dart';
import 'login_screen.dart';
import 'main_shell.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final AuthService _authService = AuthService();

  Timer? _timer;
  int _cooldown = 0;
  bool _isChecking = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = 60);
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _cooldown--);
      if (_cooldown <= 0) timer.cancel();
    });
  }

  Future<void> _check() async {
    final t = AppLocalizations.of(context)!;

    setState(() {
      _isChecking = true;
      _message = null;
    });

    final verified = await _authService.refreshAndCheckVerified();
    if (!mounted) return;

    if (verified) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainShell()),
      );
    } else {
      setState(() {
        _isChecking = false;
        _messageIsError = true;
        _message = t.notVerifiedYet;
      });
    }
  }

  Future<void> _resend() async {
    final t = AppLocalizations.of(context)!;

    final error = await _authService.resendVerificationEmail();
    if (!mounted) return;

    if (error == null) {
      _startCooldown();
      setState(() {
        _messageIsError = false;
        _message = t.verificationEmailSent;
      });
    } else {
      setState(() {
        _messageIsError = true;
        _message = t.authError(error);
      });
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: const LanguageButton(),
                ),
                Icon(Icons.mark_email_unread_outlined,
                    size: 72, color: Colors.green),
                SizedBox(height: 20),
                Text(
                  t.verifyEmailTitle,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                Text(
                  t.verifyEmailSentTo,
                  style: TextStyle(color: Colors.grey[700]),
                ),
                SizedBox(height: 4),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  t.verifyEmailInstructions,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[700]),
                ),
                SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isChecking ? null : _check,
                    child: _isChecking
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            t.iVerified,
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                  ),
                ),
                SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _cooldown > 0 ? null : _resend,
                    child: Text(
                      _cooldown > 0 ? t.resendEmailIn(_cooldown) : t.resendEmail,
                    ),
                  ),
                ),
                if (_message != null)
                  Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _messageIsError
                            ? Colors.red[700]
                            : Colors.green[800],
                      ),
                    ),
                  ),
                SizedBox(height: 12),
                TextButton(
                  onPressed: _logout,
                  child: Text(
                    t.logOut,
                    style: TextStyle(color: Colors.grey[700]),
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