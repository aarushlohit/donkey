import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class SignUpScreen extends StatefulWidget {
  final VoidCallback onLoginTap;
  final VoidCallback onSignUpSuccess;

  const SignUpScreen({
    super.key,
    required this.onLoginTap,
    required this.onSignUpSuccess,
  });

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = "Passwords do not match. Please re-enter.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authRepo = context.read<AuthRepository>();
      await authRepo.signUpWithEmail(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) {
        widget.onSignUpSuccess();
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        switch (e.code) {
          case 'email-already-in-use':
            _errorMessage = "This email is already registered. Try logging in instead!";
            break;
          case 'weak-password':
            _errorMessage = "Your password should be at least 6 characters.";
            break;
          case 'invalid-email':
            _errorMessage = "Please enter a valid email address.";
            break;
          case 'network-request-failed':
            _errorMessage = "Network error. Please check your internet connection.";
            break;
          default:
            _errorMessage = e.message ?? "Sign up failed. Please try again.";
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
                        onTap: widget.onLoginTap,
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
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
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
                            "Create your account 🌸",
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
                            "Let's make remembering little things easier.",
                            style: GoogleFonts.quicksand(
                              fontSize: 14,
                              color: const Color(0xFF795548),
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                          const SizedBox(height: 20),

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

                          // ── Name Field ──
                          _buildFieldLabel("YOUR NAME"),
                          const SizedBox(height: 6),
                          _buildTextFormField(
                            controller: _nameController,
                            hint: "Aria",
                            prefixIcon: Icons.person_outline_rounded,
                            textCapitalization: TextCapitalization.words,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return "Please enter your name";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),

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
                          const SizedBox(height: 14),

                          // ── Password Field ──
                          _buildFieldLabel("PASSWORD"),
                          const SizedBox(height: 6),
                          _buildTextFormField(
                            controller: _passwordController,
                            hint: "At least 6 characters",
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
                                return "Please create a password";
                              }
                              if (val.length < 6) {
                                return "Password must be at least 6 characters";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),

                          // ── Confirm Password Field ──
                          _buildFieldLabel("CONFIRM PASSWORD"),
                          const SizedBox(height: 6),
                          _buildTextFormField(
                            controller: _confirmPasswordController,
                            hint: "Re-type your password",
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscureConfirmPassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: const Color(0xFF9E8E84),
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Please confirm your password";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // ── Submit Button ──
                          DonkeyButton(
                            text: "Create Account 🌸",
                            onPressed: _handleSignUp,
                            isLoading: _isLoading,
                            height: 56,
                            fontSize: 16,
                          )
                              .animate()
                              .fadeIn(duration: 400.ms, delay: 300.ms)
                              .slideY(begin: 0.2, end: 0, duration: 400.ms, delay: 300.ms),
                          const SizedBox(height: 16),

                          // ── Secondary Link to Login ──
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Already have an account? ",
                                style: GoogleFonts.quicksand(
                                  fontSize: 14,
                                  color: const Color(0xFF795548),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              GestureDetector(
                                onTap: widget.onLoginTap,
                                child: Text(
                                  "Log in",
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
    TextCapitalization textCapitalization = TextCapitalization.none,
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
        textCapitalization: textCapitalization,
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
