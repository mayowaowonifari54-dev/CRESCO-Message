import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class GoogleSignInScreen extends StatefulWidget {
  const GoogleSignInScreen({super.key});

  @override
  State<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<GoogleSignInScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _floatingAnimation;
  bool _isSigningIn = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _floatingAnimation = Tween<double>(begin: -7, end: 7).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _continueWithGoogle() async {
    if (_isSigningIn) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSigningIn = true);

    try {
      if (kIsWeb) {
        await _signInWithGoogleOnWeb();
      } else {
        await _signInWithGoogleOnNative();
      }

      if (!mounted) return;
      context.go('/auth/account-setup');
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _showMessage(_friendlyFirebaseError(error));
      debugPrint(
        'Firebase Google sign-in error: ${error.code} — ${error.message}',
      );
    } on GoogleSignInException catch (error) {
      if (!mounted) return;
      if (error.code == GoogleSignInExceptionCode.canceled) {
        _showMessage('Google sign-in was cancelled.');
      } else {
        _showMessage(
          'Google sign-in could not be completed. Please try again.',
        );
      }
      debugPrint(
        'Google Sign-In error: ${error.code} — ${error.description}',
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage(
        'Google sign-in could not be completed. Please try again.',
      );
      debugPrint('Google sign-in error: $error');
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  Future<UserCredential> _signInWithGoogleOnWeb() async {
    final provider = GoogleAuthProvider();
    return FirebaseAuth.instance.signInWithPopup(provider);
  }

Future<UserCredential> _signInWithGoogleOnNative() async {
  final googleSignIn = GoogleSignIn.instance;

  await googleSignIn.initialize();

  final googleUser = await googleSignIn.authenticate();
  final googleAuth = googleUser.authentication;
  final idToken = googleAuth.idToken;

  if (idToken == null || idToken.isEmpty) {
    throw FirebaseAuthException(
      code: 'missing-google-id-token',
      message: 'Google did not return a valid authentication token.',
    );
  }

  final credential = GoogleAuthProvider.credential(
    idToken: idToken,
  );

  return FirebaseAuth.instance.signInWithCredential(
    credential,
  );
}

  String _friendlyFirebaseError(FirebaseAuthException error) {
    switch (error.code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method. '
            'Please use the sign-in method linked to your CRESCO account.';
      case 'popup-closed-by-user':
        return 'Google sign-in was cancelled.';
      case 'popup-blocked':
        return 'Your browser blocked the Google sign-in window. '
            'Allow pop-ups for CRESCO Message and try again.';
      case 'network-request-failed':
        return 'A network error occurred. Please check your connection.';
      case 'operation-not-allowed':
        return 'Google sign-in is not currently enabled for CRESCO Message.';
      case 'invalid-credential':
        return 'The Google sign-in credential is no longer valid. Please try again.';
      default:
        return error.message ??
            'Google sign-in could not be completed. Please try again.';
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EEFC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 46),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _isSigningIn ? null : () => context.pop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const CrescoBrand(showMotto: false),
                    const SizedBox(height: 26),
                    AnimatedBuilder(
                      animation: _floatingAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _floatingAnimation.value),
                          child: child,
                        );
                      },
                      child: const _GoogleArtwork(),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Continue with Google',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Use your Google account to securely authenticate your CRESCO account.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: CrescoColors.primary,
                            size: 23,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No CRESCO password is created. Google securely handles authentication.',
                              style: TextStyle(
                                color: Color(0xFF334155),
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isSigningIn ? null : _continueWithGoogle,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CrescoColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              CrescoColors.primary.withValues(alpha: 0.55),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isSigningIn
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _GoogleMark(size: 24),
                                  SizedBox(width: 12),
                                  Text(
                                    'Continue with Google',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Google provides the authentication. CRESCO still lets you choose your own CRESCO display name during account setup.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Private. Trusted. Connected.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GoogleArtwork extends StatelessWidget {
  const _GoogleArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 142,
            height: 142,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  CrescoColors.primary.withValues(alpha: 0.12),
                  CrescoColors.secondary.withValues(alpha: 0.08),
                ],
              ),
            ),
          ),
          Container(
            width: 116,
            height: 116,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: CrescoColors.primary.withValues(alpha: 0.14),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: const Center(child: _GoogleMark(size: 58)),
          ),
          const Positioned(
            top: 12,
            right: 20,
            child: _FloatingBubble(
              icon: Icons.lock_outline_rounded,
              color: CrescoColors.primary,
            ),
          ),
          const Positioned(
            bottom: 12,
            left: 18,
            child: _FloatingBubble(
              icon: Icons.check_rounded,
              color: CrescoColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingBubble extends StatelessWidget {
  const _FloatingBubble({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 21),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleMarkPainter()),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.18
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromLTWH(
      size.width * 0.10,
      size.height * 0.10,
      size.width * 0.80,
      size.height * 0.80,
    );

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.78, 1.55, false, paint);
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.77, 1.35, false, paint);
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.12, 0.95, false, paint);
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, 3.07, 1.42, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.50,
        size.height * 0.43,
        size.width * 0.40,
        size.height * 0.16,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
