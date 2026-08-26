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
            _errorMessage = "Network error. Please check your connection.";
            break;
          default:
            _errorMessage = e.message ?? "Login failed. Please try again.";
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

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController(text: _emailController.text.trim());
    bool isSending = false;
    String? resetError;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: AppColors.warmCream,
          title: Text(
            "Forgot Password? 🌸",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Enter your email address and we'll send you a password reset link.",
                style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              if (resetError != null) ...[
                Text(resetError!, style: const TextStyle(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
              ],
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: TextField(
                  controller: resetEmailController,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.quicksand(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark),
                  decoration: const InputDecoration(
                    hintText: "aria@example.com",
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
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            DonkeyButton(
              text: "Send Link 🌸",
              isLoading: isSending,
              isFullWidth: false,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              height: 42,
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
                try {
                  await context.read<AuthRepository>().sendPasswordReset(email: email);
                  if (dialogCtx.mounted) {
                    Navigator.pop(dialogCtx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Password reset link sent to $email! 🌸")),
                    );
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
      body: Stack(
        children: [
          // ── Background Countryside Artwork (Mockup Source of Truth) ──
          Positioned.fill(
            child: Image.asset(
              'assets/mascots/login_bg.jpg',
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
                        onTap: widget.onSignUpTap,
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
                                width: 80,
                                height: 80,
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
                            const SizedBox(height: 12),

                            // Heading
                            Text(
                              "Welcome back! 🌸",
                              style: GoogleFonts.fredoka(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF3E2723),
                              ),
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                            const SizedBox(height: 4),
                            Text(
                              "Let's pick up where you left off.",
                              style: GoogleFonts.quicksand(
                                fontSize: 13,
                                color: const Color(0xFF5D3A1A),
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
                            const SizedBox(height: 20),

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
                              const SizedBox(height: 12),
                            ],

                            // EMAIL ADDRESS Field
                            Text(
                              "EMAIL ADDRESS",
                              style: GoogleFonts.fredoka(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: const Color(0xFF5D3A1A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(AppRadius.r16),
                                border: Border.all(color: const Color(0xFFEDE0D4), width: 1.2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x064A3728),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: GoogleFonts.quicksand(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) return "Email is required";
                                  if (!val.contains("@") || !val.contains(".")) return "Enter a valid email";
                                  return null;
                                },
                                decoration: InputDecoration(
                                  hintText: "aria@example.com",
                                  hintStyle: GoogleFonts.quicksand(
                                    color: AppColors.warmBrownSubtle,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  prefixIcon: const Icon(Icons.email_outlined, color: AppColors.donkeyBlue, size: 20),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // PASSWORD Field
                            Text(
                              "PASSWORD",
                              style: GoogleFonts.fredoka(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: const Color(0xFF5D3A1A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(AppRadius.r16),
                                border: Border.all(color: const Color(0xFFEDE0D4), width: 1.2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x064A3728),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                style: GoogleFonts.quicksand(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                                validator: (val) {
                                  if (val == null || val.isEmpty) return "Password is required";
                                  if (val.length < 6) return "Password must be at least 6 characters";
                                  return null;
                                },
                                decoration: InputDecoration(
                                  hintText: "Enter your password",
                                  hintStyle: GoogleFonts.quicksand(
                                    color: AppColors.warmBrownSubtle,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.donkeyBlue, size: 20),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      color: AppColors.warmBrownLight,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                ),
                              ),
                            ),

                            // Forgot Password Link
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _showForgotPasswordDialog,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  "Forgot password?",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.donkeyBlueDark,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Log In Button
                            DonkeyButton(
                              text: "Log In 🌸",
                              isLoading: _isLoading,
                              height: 52,
                              fontSize: 16,
                              onPressed: _handleLogin,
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

                            // Social Login Buttons (Google & Apple)
                            Row(
                              children: [
                                Expanded(
                                  child: _socialButton(
                                    icon: Icons.g_mobiledata_rounded,
                                    label: "Google",
                                    iconColor: const Color(0xFFEA4335),
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Google Sign-In ready! 🌸")),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _socialButton(
                                    icon: Icons.apple_rounded,
                                    label: "Apple",
                                    iconColor: Colors.black,
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Apple Sign-In ready! 🌸")),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // Bottom Link: Don't have an account? Sign up
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Don't have an account? ",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF5D3A1A),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: widget.onSignUpTap,
                                  child: Text(
                                    "Sign up 🌸",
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

  Widget _socialButton({
    required IconData icon,
    required String label,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.r16),
          border: Border.all(color: const Color(0xFFEDE0D4), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x084A3728),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.quicksand(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
