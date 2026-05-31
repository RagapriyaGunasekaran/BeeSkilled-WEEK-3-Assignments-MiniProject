import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'news_screen.dart';

// ── Retro Palette Configuration ──
const kCreamVanilla = Color(0xFFEFE6DD); 
const kCherryCola   = Color(0xFF9A0002); 
const kPureWhite    = Color(0xFFFFFFFF); 
const kDeepEspresso = Color(0xFF2B1B17); 
const kMutedBrown   = Color(0xFF8A7E72); 
const kSoftRed      = Color(0xFFFFEAEA); 
const kBrightRed    = Color(0xFFD32F2F); 

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoginMode = true;
  bool _isLoading = false;
  bool _obscurePassword = true;

  // ── 1. Comprehensive Firebase Error Verification Handling ──
  void _handleAuthError(dynamic e) {
    String errorMessage = 'An unexpected verification error occurred.';

    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No registered account found with this email.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password. Please verify and try again.';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid login credentials. Please check your inputs.';
          break;
        case 'email-already-in-use':
          errorMessage = 'This email address is already registered.';
          break;
        case 'weak-password':
          errorMessage = 'Password security profile too weak. Minimum 6 characters required.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address structural format is invalid.';
          break;
        case 'user-disabled':
          errorMessage = 'This user account has been disabled by administration.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many attempts. Access temporarily locked for safety.';
          break;
        default:
          errorMessage = e.message ?? errorMessage;
      }
    } else {
      errorMessage = e.toString();
    }

    _showNotification(errorMessage, isError: true);
  }

  void _showNotification(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message, 
          style: TextStyle(color: isError ? kBrightRed : kDeepEspresso, fontWeight: FontWeight.w600)
        ),
        backgroundColor: isError ? kSoftRed : const Color(0xFFE2F0D9), // Light green for success
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ── 2. Standard Email/Password Auth execution ──
  Future<void> _submitAuthForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      if (_isLoginMode) {
        await _auth.signInWithEmailAndPassword(email: email, password: password);
      } else {
        await _auth.createUserWithEmailAndPassword(email: email, password: password);
      }

      if (!mounted) return;
      _navigateToHome();
    } catch (e) {
      _handleAuthError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Enhanced Feature: Continue with Google Option ──
  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      // Direct assignment of your generated Web Client ID key
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: '637693706733-cbvc3p6cqgd4k55euf6urhq2digfp4tt.apps.googleusercontent.com',
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return; 
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
      
      if (!mounted) return;
      _navigateToHome();
    } catch (e) {
      _handleAuthError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── 4. Enhanced Feature: Forgot Password Reset Flow ──
  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showNotification('Please type your email address first to receive a reset link.', isError: true);
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _showNotification('Password recovery link dispatched to $email safely.');
    } catch (e) {
      _handleAuthError(e);
    }
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const NewsScreen()),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCreamVanilla,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(28.0),
            decoration: BoxDecoration(
              color: kPureWhite,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: kCherryCola.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(color: kCreamVanilla, shape: BoxShape.circle),
                      child: const Icon(Icons.menu_book_rounded, color: kCherryCola, size: 36),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _isLoginMode ? 'Welcome Back' : 'Create Account',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kCherryCola, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isLoginMode ? 'Sign in to check today\'s top headlines' : 'Sign up to discover global trends',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kMutedBrown, fontSize: 13),
                  ),
                  const SizedBox(height: 32),

                  // Email Input Field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: kDeepEspresso, fontSize: 15),
                    decoration: _buildInputDecoration(labelText: 'Email Address', prefixIcon: Icons.email_outlined),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Please enter your email.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Password Input Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(color: kDeepEspresso, fontSize: 15),
                    decoration: _buildInputDecoration(labelText: 'Password', prefixIcon: Icons.lock_outline_rounded).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: kMutedBrown, size: 20),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Please enter your password.';
                      if (value.length < 6) return 'Password must be at least 6 characters.';
                      return null;
                    },
                  ),

                  // Forgot Password Action Trigger (Only visible during Login Mode)
                  if (_isLoginMode) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _handleForgotPassword,
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(color: kCherryCola, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ] else const SizedBox(height: 20),

                  // Submit Button / Loader
                  _isLoading
                      ? const Padding(padding: EdgeInsets.all(16.0), child: Center(child: CircularProgressIndicator(color: kCherryCola)))
                      : GestureDetector(
                          onTap: _submitAuthForm,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(color: kCherryCola, borderRadius: BorderRadius.circular(16)),
                            child: Text(_isLoginMode ? 'Sign In' : 'Sign Up', textAlign: TextAlign.center, style: const TextStyle(color: kCreamVanilla, fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                  const SizedBox(height: 16),

                  // ── Divider Graphic ──
                  Row(
                    children: [
                      Expanded(child: Divider(color: kMutedBrown.withOpacity(0.3), thickness: 1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or', style: TextStyle(color: kMutedBrown.withOpacity(0.7), fontSize: 12)),
                      ),
                      Expanded(child: Divider(color: kMutedBrown.withOpacity(0.3), thickness: 1)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Enhanced & Fixed Google Sign-In Action Container ──
GestureDetector(
  onTap: _isLoading ? null : _signInWithGoogle,
  child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    decoration: BoxDecoration(
      color: kPureWhite,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: kMutedBrown.withOpacity(0.4)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min, // Prevents row from expanding infinitely
      children: [
        // Clean native material icon instead of a flaky, blocking web image URL
        const Icon(
          Icons.g_mobiledata_rounded, 
          color: kDeepEspresso, 
          size: 28,
        ),
        const SizedBox(width: 8),
        Expanded( // Dynamically forces text sizing to completely eliminate horizontal layout overflow
          child: Text(
            'Continue with Google',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: kDeepEspresso, 
              fontWeight: FontWeight.w600,
              fontSize: MediaQuery.of(context).size.width < 360 ? 13 : 15,
            ),
          ),
        ),
      ],
    ),
  ),
),
                  const SizedBox(height: 24),

                  // Switch Mode Toggle Footer
                  GestureDetector(
                    onTap: () => setState(() {
                      _formKey.currentState?.reset();
                      _isLoginMode = !_isLoginMode;
                    }),
                    child: Text(
                      _isLoginMode ? "Don't have an account? Sign Up" : "Already have an account? Sign In",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: kCherryCola, fontSize: 14, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({required String labelText, required IconData prefixIcon}) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: kMutedBrown, fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: kMutedBrown, size: 20),
      filled: true,
      fillColor: kCreamVanilla.withOpacity(0.4),
      errorStyle: const TextStyle(color: kBrightRed, fontWeight: FontWeight.w500),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: kMutedBrown.withOpacity(0.2))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: kCherryCola, width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: kBrightRed)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: kBrightRed, width: 1.5)),
    );
  }
}