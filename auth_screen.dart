import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool obscure = true;
  bool obscureConfirm = true;
  bool loading = false;
  bool rememberMe = true;
  String? errorMessage;
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(
        () => errorMessage =
            'Enter a valid email address (example: name@hospital.com)',
      );
      return;
    }
    if (!isLogin && passwordController.text != confirmController.text) {
      setState(() => errorMessage = 'Passwords do not match');
      return;
    }
    setState(() {
      loading = true;
      errorMessage = null;
    });
    try {
      if (isLogin) {
        // "Remember me": stay signed in after the browser is closed, or only
        // for this browser tab. (Only browsers support this setting.)
        if (kIsWeb) {
          await FirebaseAuth.instance.setPersistence(
            rememberMe ? Persistence.LOCAL : Persistence.SESSION,
          );
        }
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        await credential.user?.updateDisplayName(nameController.text.trim());
        if (credential.user != null) {
          try {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(credential.user!.uid)
                .set({
                  'fullName': nameController.text.trim(),
                  'email': email,
                  'phoneNumber': phoneController.text.trim(),
                  'registrationDate': FieldValue.serverTimestamp(),
                  'role': 'administrator',
                });
          } on FirebaseException catch (error) {
            final detail =
                'Firestore profile creation failed [${error.code}]: ${error.message ?? error.toString()}';
            debugPrint(detail);
            try {
              await credential.user?.delete();
            } on FirebaseException catch (cleanupError) {
              debugPrint(
                'Could not roll back newly created Firebase account '
                '[${cleanupError.code}]: ${cleanupError.message}',
              );
              await FirebaseAuth.instance.signOut();
            }
            setState(() => errorMessage = detail);
            return;
          }
        }
      }
    } on FirebaseAuthException catch (error) {
      final detail = '[${error.code}] ${error.message ?? error.toString()}';
      debugPrint('LUNA CARE registration: $detail');
      setState(() => errorMessage = detail);
    } on FirebaseException catch (error) {
      final detail =
          'Firebase [${error.code}]: ${error.message ?? error.toString()}';
      debugPrint('LUNA CARE Firebase error: $detail');
      setState(() => errorMessage = detail);
    } catch (error, stackTrace) {
      final detail = 'Unexpected error: ${error.runtimeType}: $error';
      debugPrint(detail);
      debugPrintStack(stackTrace: stackTrace);
      setState(() => errorMessage = detail);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String _authError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'user-not-found':
      case 'invalid-credential':
        return 'Email or password is incorrect';
      case 'wrong-password':
        return 'Password is incorrect';
      case 'email-already-in-use':
        return 'An account already exists for this email';
      case 'weak-password':
        return 'Password must be at least 6 characters';
      case 'network-request-failed':
        return 'No internet connection';
      default:
        return error.message ?? 'Authentication failed';
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          if (!compact)
            Expanded(
              flex: 11,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/photo1.jpg', fit: BoxFit.cover),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x66102A43), Color(0xD9102A43)],
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 48,
                    bottom: 48,
                    right: 48,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LUNA CARE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 3,
                          ),
                        ),
                        SizedBox(height: 18),
                        Text(
                          'Care that feels\nmore human.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            height: 1.08,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Connected teams. Better decisions. Healthier outcomes.',
                          style: TextStyle(
                            color: Color(0xFFE3EDF7),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            flex: compact ? 1 : 8,
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 24 : 56,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppTheme.blue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.local_hospital_rounded,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'LUNA CARE',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.navy,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 38),
                        Text(
                          isLogin ? 'Welcome back' : 'Create your account',
                          style: const TextTheme().headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isLogin
                              ? 'Sign in to manage your hospital workspace.'
                              : 'Join the LUNA CARE care team.',
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                        const SizedBox(height: 28),
                        if (!isLogin) ...[
                          _field(
                            'Full name',
                            Icons.person_outline,
                            controller: nameController,
                          ),
                          const SizedBox(height: 14),
                          _field(
                            'Phone number',
                            Icons.phone_outlined,
                            keyboard: TextInputType.phone,
                            controller: phoneController,
                          ),
                          const SizedBox(height: 14),
                        ],
                        _field(
                          'Email address',
                          Icons.email_outlined,
                          keyboard: TextInputType.emailAddress,
                          controller: emailController,
                        ),
                        const SizedBox(height: 14),
                        _passwordField(
                          'Password',
                          obscure,
                          () => setState(() => obscure = !obscure),
                          passwordController,
                        ),
                        if (!isLogin) ...[
                          const SizedBox(height: 14),
                          _passwordField(
                            'Confirm password',
                            obscureConfirm,
                            () => setState(
                              () => obscureConfirm = !obscureConfirm,
                            ),
                            confirmController,
                          ),
                        ],
                        if (isLogin) ...[
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () =>
                                    setState(() => rememberMe = !rememberMe),
                                child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Checkbox(
                                      value: rememberMe,
                                      onChanged: (value) => setState(
                                        () => rememberMe = value ?? true,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Remember me',
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  if (emailController.text.trim().isEmpty) {
                                    setState(
                                      () => errorMessage =
                                          'Enter your email first',
                                    );
                                    return;
                                  }
                                  try {
                                    await FirebaseAuth.instance
                                        .sendPasswordResetEmail(
                                          email: emailController.text.trim(),
                                        );
                                    setState(
                                      () => errorMessage =
                                          'Password reset email sent',
                                    );
                                  } on FirebaseAuthException catch (error) {
                                    setState(
                                      () => errorMessage = _authError(error),
                                    );
                                  }
                                },
                                child: const Text('Forgot password?'),
                              ),
                            ],
                          ),
                        ],
                        if (errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: errorMessage!.contains('sent')
                                  ? AppTheme.green.withValues(alpha: .10)
                                  : Colors.red.withValues(alpha: .08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              errorMessage!,
                              style: TextStyle(
                                color: errorMessage!.contains('sent')
                                    ? const Color(0xFF29966F)
                                    : Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: loading ? null : submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(isLogin ? 'Sign in' : 'Create account'),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: TextButton(
                            onPressed: () => setState(() => isLogin = !isLogin),
                            child: Text(
                              isLogin
                                  ? 'New to LUNA CARE? Create an account'
                                  : 'Already have an account? Sign in',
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
        ],
      ),
    );
  }

  Widget _field(
    String label,
    IconData icon, {
    TextInputType? keyboard,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      validator: (value) {
        if (value == null || value.trim().isEmpty) return '$label is required';
        if (label == 'Email address' &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
          return 'Enter a valid email address';
        }
        if (label == 'Phone number' && value.trim().length < 7) {
          return 'Enter a valid phone number';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: AppTheme.muted),
      ),
    );
  }

  Widget _passwordField(
    String label,
    bool obscured,
    VoidCallback toggle,
    TextEditingController controller,
  ) {
    return TextFormField(
      controller: controller,
      obscureText: obscured,
      validator: (value) {
        if (value == null || value.isEmpty) return '$label is required';
        if (value.length < 6) return 'Password must be at least 6 characters';
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(
          Icons.lock_outline,
          size: 20,
          color: AppTheme.muted,
        ),
        suffixIcon: IconButton(
          onPressed: toggle,
          icon: Icon(
            obscured
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
      ),
    );
  }
}
