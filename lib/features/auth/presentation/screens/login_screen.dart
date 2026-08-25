import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onSignUpTap;
  final VoidCallback onLoginSuccess;

  const LoginScreen({
    super.key,
    required this.onSignUpTap,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final authRepo = context.read<AuthRepository>();
      await authRepo.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) {
        widget.onLoginSuccess();
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        switch (e.code) {
          case 'user-not-found':
            _errorMessage = "No account found with this email. Please sign up!";
            break;
          case 'wrong-password':
          case 'invalid-credential':
            _errorMessage = "Incorrect password. Please check and try again.";
            break;
          case 'invalid-email':
            _errorMessage = "Please enter a valid email address.";
            break;
          case 'network-request-failed':
            _errorMessage = "Network error. Please check your internet connection.";
            break;
          case 'user-disabled':
            _errorMessage = "This user account has been disabled.";
            break;
          default:
            _errorMessage = e.message ?? "Login failed. Please try again.";
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = "An unexpected error occurred: ${e.toString()}";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController(text: _emailController.text.trim());
    bool isSending = false;
    String? resetError;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r28)),
          backgroundColor: const Color(0xFFFBF8F3),
          title: Row(
            children: [
              Text(
                "Reset Password 🔑",
                style: GoogleFonts.fredoka(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF5D3A1A),
                  fontSize: 20,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Enter your email address and we'll send you a password reset link.",
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  color: const Color(0xFF795548),
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              if (resetError != null) ...[
                Text(
                  resetError!,
                  style: const TextStyle(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
              ],
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r16),
                  border: Border.all(color: const Color(0xFFE8DFD8)),
                ),
                child: TextFormField(
                  controller: resetEmailController,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3E2723),
                  ),
                  decoration: const InputDecoration(
                    hintText: "your.email@example.com",
                    prefixIcon: Icon(Icons.email_outlined, color: AppColors.donkeyBlue, size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(
                "Cancel",
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF795548),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            DonkeyButton(
              text: "Send Link 🌸",
              isLoading: isSending,
              isFullWidth: false,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              height: 44,
              onPressed: () async {
                final email = resetEmailController.text.trim();
                if (email.isEmpty || !email.contains("@")) {
                  setDialogState(() => resetError = "Please enter a valid email.");
                  return;
                }
                setDialogState(() {
                  isSending = true;
                  resetError = null;
                });
                final authRepo = context.read<AuthRepository>();
                final nav = Navigator.of(dialogCtx);
                try {
                  await authRepo.sendPasswordReset(email: email);
                  if (mounted) {
                    nav.pop();
                    setState(() {
                      _infoMessage = "Password reset link sent to $email! 🌸";
                    });
                  }
                } catch (e) {
                  setDialogState(() {
                    isSending = false;
                    resetError = "Failed to send reset link: ${e.toString()}";
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEBF5FC),
      body: Stack(
        children: [
          // ── Background Welcome Nature Environment ──
          Positioned.fill(
            child: Image.asset(
              'assets/mascots/welcomescreen.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFE5F3FD),
                        Color(0xFFF3FAF0),
                        Color(0xFFDCF2CF),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Frosted Soft Backdrop Overlay ──
          Positioned.fill(
            child: Container(
              color: const Color(0xFFFBF8F3).withValues(alpha: 0.88),
            ),
          ),

          // ── Safe Area Form Content ──
          SafeArea(
            child: Column(
              children: [
                // ── Top Navigation Bar ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onSignUpTap,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0x104A3728),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Color(0xFF5D3A1A),
                            size: 20,
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),

                // ── Scrollable Form Body ──
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Top Avatar / Mascot ──
                          Center(
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFE0D5C9),
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.donkeyBlue.withValues(alpha: 0.18),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Image.asset(
                                  'assets/mascots/Avatars/donkey.png',
                                  fit: BoxFit.contain,
                                  semanticLabel: 'DONKEY app avatar',
                                  errorBuilder: (context, error, stackTrace) => Image.asset('assets/icons/app_icon.png'),
                                ),
                              ),
                            ),
                          )
                              .animate()
                              .scale(duration: 500.ms, curve: Curves.easeOutBack),
                          const SizedBox(height: 14),

                          // ── Title & Subtitle ──
                          Text(
                            "Welcome back! 💙",
                            style: GoogleFonts.fredoka(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF5D3A1A),
                              letterSpacing: 0.2,
                            ),
                            textAlign: TextAlign.center,
                          ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                          const SizedBox(height: 4),
                          Text(
                            "Your little friends missed you.",
                            style: GoogleFonts.quicksand(
                              fontSize: 14,
                              color: const Color(0xFF795548),
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                          const SizedBox(height: 24),

                          // ── Info Banner ──
                          if (_infoMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.successLight,
                                borderRadius: BorderRadius.circular(AppRadius.r16),
                                border: Border.all(color: AppColors.success.withValues(alpha: 0.3), width: 1.2),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _infoMessage!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // ── Error Banner ──
                          if (_errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.dangerLight,
                                borderRadius: BorderRadius.circular(AppRadius.r16),
                                border: Border.all(color: AppColors.danger.withValues(alpha: 0.3), width: 1.2),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().shake(duration: 300.ms),
                            const SizedBox(height: 14),
                          ],

                          // ── Email Field ──
                          _buildFieldLabel("EMAIL ADDRESS"),
                          const SizedBox(height: 6),
                          _buildTextFormField(
                            controller: _emailController,
                            hint: "aria@example.com",
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return "Please enter your email";
                              }
                              if (!val.contains("@") || !val.contains(".")) {
                                return "Please enter a valid email address";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // ── Password Field ──
                          _buildFieldLabel("PASSWORD"),
                          const SizedBox(height: 6),
                          _buildTextFormField(
                            controller: _passwordController,
                            hint: "Your password",
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: const Color(0xFF9E8E84),
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Please enter your password";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),

                          // ── Forgot Password Link ──
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: _showForgotPasswordDialog,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  "Forgot password?",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.donkeyBlue,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ── Submit Button ──
                          DonkeyButton(
                            text: "Log In 💙",
                            onPressed: _handleLogin,
                            isLoading: _isLoading,
                            height: 56,
                            fontSize: 16,
                          )
                              .animate()
                              .fadeIn(duration: 400.ms, delay: 300.ms)
                              .slideY(begin: 0.2, end: 0, duration: 400.ms, delay: 300.ms),
                          const SizedBox(height: 16),

                          // ── Secondary Link to Sign Up ──
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: GoogleFonts.quicksand(
                                  fontSize: 14,
                                  color: const Color(0xFF795548),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              GestureDetector(
                                onTap: widget.onSignUpTap,
                                child: Text(
                                  "Sign up",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.donkeyBlue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.fredoka(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
        color: const Color(0xFF5D3A1A),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(color: const Color(0xFFE8DFD8), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0A4A3728),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: GoogleFonts.quicksand(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF3E2723),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.quicksand(
            color: const Color(0xFFAEA39C),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.only(left: 12, right: 10),
            child: Icon(prefixIcon, color: AppColors.donkeyBlue, size: 20),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          suffixIcon: suffixIcon,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
        validator: validator,
      ),
    );
  }
}
