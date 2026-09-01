import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class SignupScreen extends StatefulWidget {
  final VoidCallback onLoginTap;
  final VoidCallback onSignupSuccess;

  const SignupScreen({
    super.key,
    required this.onLoginTap,
    required this.onSignupSuccess,
  });

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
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

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _errorMessage = "Passwords do not match!");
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
        widget.onSignupSuccess();
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        switch (e.code) {
          case 'email-already-in-use':
            _errorMessage = "An account already exists with this email.";
            break;
          case 'weak-password':
            _errorMessage = "The password provided is too weak.";
            break;
          case 'invalid-email':
            _errorMessage = "Please provide a valid email address.";
            break;
          default:
            _errorMessage = e.message ?? "Registration failed. Please try again.";
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = "An error occurred: ${e.toString()}";
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final authRepo = context.read<AuthRepository>();
      await authRepo.signInWithGoogle();
      if (mounted && authRepo.isAuthenticated) {
        widget.onSignupSuccess();
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message ?? "Google Sign-In failed. Please try again.";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Google Sign-In could not complete: ${e.toString()}";
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Background Cherry Blossom Artwork (Official clean background) ──
          Positioned.fill(
            child: Image.asset(
              'assets/mascots/signup.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.warmCream,
              ),
            ),
          ),

          // ── Form Overlay Content ──
          SafeArea(
            child: Column(
              children: [
                // Top Navigation Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onLoginTap,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderSoft, width: 1.2),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x124A3728),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.warmBrown,
                            size: 20,
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),

                // Scrollable Form Container
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Donkey Avatar Badge
                            Center(
                              child: Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFFE8DFD8), width: 3),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x184A3728),
                                      blurRadius: 16,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Image.asset(
                                    'assets/mascots/Avatars/donkey.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (ctx, err, st) => Image.asset('assets/characters/donkey/donkey_happy.png'),
                                  ),
                                ),
                              ),
                            ).animate().scale(duration: 450.ms, curve: Curves.easeOutBack),
                            const SizedBox(height: 10),

                            // Heading
                            Text(
                              "Create your account 🌸",
                              style: GoogleFonts.fredoka(
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF3E2723),
                              ),
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                            const SizedBox(height: 4),
                            Text(
                              "Let's make remembering little things easier.",
                              style: GoogleFonts.quicksand(
                                fontSize: 13,
                                color: const Color(0xFF5D3A1A),
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
                            const SizedBox(height: 16),

                            // Error Message Banner
                            if (_errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEBEE),
                                  borderRadius: BorderRadius.circular(AppRadius.r16),
                                  border: Border.all(color: const Color(0xFFFFCDD2)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: GoogleFonts.quicksand(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFFC62828),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],

                            // YOUR NAME Field
                            _inputLabel("YOUR NAME"),
                            const SizedBox(height: 5),
                            _customTextField(
                              controller: _nameController,
                              hint: "Aria",
                              icon: Icons.person_outline_rounded,
                              validator: (v) => v == null || v.trim().isEmpty ? "Name is required" : null,
                            ),
                            const SizedBox(height: 12),

                            // EMAIL ADDRESS Field
                            _inputLabel("EMAIL ADDRESS"),
                            const SizedBox(height: 5),
                            _customTextField(
                              controller: _emailController,
                              hint: "aria@example.com",
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return "Email is required";
                                if (!v.contains("@") || !v.contains(".")) return "Enter a valid email";
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // PASSWORD Field
                            _inputLabel("PASSWORD"),
                            const SizedBox(height: 5),
                            _customTextField(
                              controller: _passwordController,
                              hint: "At least 6 characters",
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                              validator: (v) => v != null && v.length >= 6 ? null : "Password must be at least 6 characters",
                            ),
                            const SizedBox(height: 12),

                            // CONFIRM PASSWORD Field
                            _inputLabel("CONFIRM PASSWORD"),
                            const SizedBox(height: 5),
                            _customTextField(
                              controller: _confirmPasswordController,
                              hint: "Re-type your password",
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscureConfirmPassword,
                              onToggleObscure: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                              validator: (v) {
                                if (v == null || v.isEmpty) return "Confirm password is required";
                                if (v != _passwordController.text) return "Passwords do not match";
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                             // Create Account Button
                            DonkeyButton(
                              text: "Create Account 🌸",
                              isLoading: _isLoading,
                              height: 52,
                              fontSize: 16,
                              onPressed: _handleSignup,
                            ),
                            const SizedBox(height: 18),

                            // OR CONTINUE WITH Divider
                            Row(
                              children: [
                                const Expanded(child: Divider(color: Color(0xFFD4C8BE), height: 1)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    "OR CONTINUE WITH",
                                    style: GoogleFonts.fredoka(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.9,
                                      color: const Color(0xFF795548),
                                    ),
                                  ),
                                ),
                                const Expanded(child: Divider(color: Color(0xFFD4C8BE), height: 1)),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Single Full-Width Google Sign-In Button
                            _googleButton(
                              onTap: _handleGoogleSignIn,
                            ),
                            const SizedBox(height: 18),

                            // Bottom Link: Already have an account? Log in
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Already have an account? ",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF5D3A1A),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: widget.onLoginTap,
                                  child: Text(
                                    "Log in",
                                    style: GoogleFonts.quicksand(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.donkeyBlueDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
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

  Widget _googleButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.r16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A4A3728),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/google_logo.png',
              width: 22,
              height: 22,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata_rounded, size: 24, color: Color(0xFFEA4335)),
            ),
            const SizedBox(width: 10),
            Text(
              "Continue with Google",
              style: GoogleFonts.quicksand(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.fredoka(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: const Color(0xFF5D3A1A),
      ),
    );
  }

  Widget _customTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x084A3728),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: GoogleFonts.quicksand(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.quicksand(
            color: AppColors.warmBrownSubtle,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: AppColors.donkeyBlue, size: 20),
          suffixIcon: onToggleObscure != null
              ? IconButton(
                  icon: Icon(
                    obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppColors.warmBrownLight,
                    size: 20,
                  ),
                  onPressed: onToggleObscure,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}
