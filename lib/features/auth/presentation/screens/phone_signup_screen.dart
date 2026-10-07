import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class PhoneSignupScreen extends StatefulWidget {
  const PhoneSignupScreen({super.key});

  @override
  State<PhoneSignupScreen> createState() => _PhoneSignupScreenState();
}

class _PhoneSignupScreenState extends State<PhoneSignupScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  final TextEditingController _phoneController = TextEditingController();

  String _selectedCountryCode = '+234';
  String _selectedCountryName = 'Nigeria';
  bool _isSendingCode = false;

  final List<PhoneCountry> _countries = const <PhoneCountry>[
    PhoneCountry(
      name: 'Nigeria',
      code: '+234',
      localDigits: 10,
      flag: '🇳🇬',
    ),
    PhoneCountry(
      name: 'United States',
      code: '+1',
      localDigits: 10,
      flag: '🇺🇸',
    ),
    PhoneCountry(
      name: 'Canada',
      code: '+1',
      localDigits: 10,
      flag: '🇨🇦',
    ),
    PhoneCountry(
      name: 'United Kingdom',
      code: '+44',
      localDigits: 10,
      flag: '🇬🇧',
    ),
    PhoneCountry(
      name: 'France',
      code: '+33',
      localDigits: 9,
      flag: '🇫🇷',
    ),
    PhoneCountry(
      name: 'Germany',
      code: '+49',
      localDigits: 10,
      flag: '🇩🇪',
    ),
    PhoneCountry(
      name: 'South Africa',
      code: '+27',
      localDigits: 9,
      flag: '🇿🇦',
    ),
    PhoneCountry(
      name: 'Ghana',
      code: '+233',
      localDigits: 9,
      flag: '🇬🇭',
    ),
    PhoneCountry(
      name: 'Kenya',
      code: '+254',
      localDigits: 9,
      flag: '🇰🇪',
    ),
    PhoneCountry(
      name: 'United Arab Emirates',
      code: '+971',
      localDigits: 9,
      flag: '🇦🇪',
    ),
    PhoneCountry(
      name: 'India',
      code: '+91',
      localDigits: 10,
      flag: '🇮🇳',
    ),
    PhoneCountry(
      name: 'Australia',
      code: '+61',
      localDigits: 9,
      flag: '🇦🇺',
    ),
    PhoneCountry(
      name: 'Japan',
      code: '+81',
      localDigits: 10,
      flag: '🇯🇵',
    ),
    PhoneCountry(
      name: 'Brazil',
      code: '+55',
      localDigits: 11,
      flag: '🇧🇷',
    ),
    PhoneCountry(
      name: 'Netherlands',
      code: '+31',
      localDigits: 9,
      flag: '🇳🇱',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  PhoneCountry get _selectedCountry {
    return _countries.firstWhere(
      (PhoneCountry country) =>
          country.code == _selectedCountryCode &&
          country.name == _selectedCountryName,
    );
  }

  String _getE164PhoneNumber() {
    final digits = _phoneController.text.replaceAll(
      RegExp(r'\D'),
      '',
    );

    return '$_selectedCountryCode$digits';
  }

  Future<void> _continue() async {
    if (_isSendingCode) return;

    final digits = _phoneController.text.replaceAll(
      RegExp(r'\D'),
      '',
    );

    if (digits.isEmpty) {
      _showMessage('Please enter your phone number.');
      return;
    }

    final expectedDigits = _selectedCountry.localDigits;

    if (digits.length != expectedDigits) {
      _showMessage(
        'Please enter a valid $_selectedCountryName phone number.',
      );
      return;
    }

    final phoneNumber = _getE164PhoneNumber();

    setState(() {
      _isSendingCode = true;
    });

    try {
      if (kIsWeb) {
        final confirmationResult =
            await FirebaseAuth.instance.signInWithPhoneNumber(
          phoneNumber,
        );

        if (!mounted) return;

        setState(() {
          _isSendingCode = false;
        });

        context.push(
          '/auth/signup/phone/verification',
          extra: PhoneVerificationData(
            phoneNumber: phoneNumber,
            confirmationResult: confirmationResult,
          ),
        );

        return;
      }

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await FirebaseAuth.instance.signInWithCredential(
              credential,
            );

            if (!mounted) return;

            context.go('/auth/account-setup');
          } on FirebaseAuthException catch (error) {
            if (!mounted) return;

            _showFirebaseError(error);
          }
        },
        verificationFailed: (FirebaseAuthException error) {
          if (!mounted) return;

          _showFirebaseError(error);
        },
        codeSent: (
          String verificationId,
          int? resendToken,
        ) {
          if (!mounted) return;

          context.push(
            '/auth/signup/phone/verification',
            extra: PhoneVerificationData(
              phoneNumber: phoneNumber,
              verificationId: verificationId,
              resendToken: resendToken,
            ),
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // The user can still manually enter the SMS code.
        },
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;

      _showFirebaseError(error);
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'We could not send the verification code. Please try again.',
      );

      debugPrint(
        'Phone authentication error: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSendingCode = false;
        });
      }
    }
  }

  String _friendlyFirebaseError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-phone-number':
        return 'The phone number is invalid.';

      case 'operation-not-allowed':
        return 'Phone authentication is not currently available for this Firebase project.';

      case 'too-many-requests':
        return 'Too many verification attempts. Please wait and try again later.';

      case 'quota-exceeded':
        return 'The phone verification limit has been reached. Please try again later.';

      case 'captcha-check-failed':
        return 'The security verification failed. Please try again.';

      case 'app-not-authorized':
        return 'This application is not authorized for Firebase phone authentication.';

      case 'network-request-failed':
        return 'A network error occurred. Please check your connection.';

      default:
        return error.message ??
            'We could not send the verification code. Please try again.';
    }
  }

  void _showFirebaseError(FirebaseAuthException error) {
    debugPrint(
      'Firebase phone auth error: ${error.code} — ${error.message}',
    );

    _showMessage(
      _friendlyFirebaseError(error),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(
              vertical: 12,
            ),
            children: _countries.map(
              (PhoneCountry country) {
                final isSelected =
                    country.name == _selectedCountryName &&
                    country.code == _selectedCountryCode;

                return ListTile(
                  leading: Text(
                    country.flag,
                    style: const TextStyle(
                      fontSize: 24,
                    ),
                  ),
                  title: Text(
                    country.name,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '${country.localDigits} digits',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                    ),
                  ),
                  trailing: Text(
                    country.code,
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  selected: isSelected,
                  selectedTileColor:
                      CrescoColors.primary.withValues(alpha: 0.08),
                  onTap: () {
                    setState(() {
                      _selectedCountryCode = country.code;
                      _selectedCountryName = country.name;
                      _phoneController.clear();
                    });

                    Navigator.of(context).pop();
                  },
                );
              },
            ).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 207, 220, 248),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _BackButton(
                          onTap: () => context.pop(),
                        ),
                        const Spacer(),
                      ],
                    ),

                    const SizedBox(height: 6),

                    const CrescoBrand(
                      showMotto: false,
                    ),

                    const SizedBox(height: 28),

                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final movement =
                            math.sin(_controller.value * math.pi * 2) * 4;

                        return Transform.translate(
                          offset: Offset(0, movement),
                          child: child,
                        );
                      },
                      child: const _PhoneArtwork(),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Continue with Phone',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Enter your phone number and we’ll use it to verify your account.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 26),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Phone number',
                        style: const TextStyle(
                          color: Color(0xFF334155),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap:
                                _isSendingCode ? null : _showCountryPicker,
                            borderRadius: BorderRadius.circular(17),
                            child: Ink(
                              height: 58,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(
                                  color: const Color(0xFFDCE4F2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _selectedCountry.flag,
                                    style: const TextStyle(
                                      fontSize: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    _selectedCountryCode,
                                    style: const TextStyle(
                                      color: Color(0xFF334155),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xFF64748B),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            enabled: !_isSendingCode,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(
                                _selectedCountry.localDigits,
                              ),
                            ],
                            onSubmitted: (_) => _continue(),
                            style: const TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 15,
                            ),
                            decoration: InputDecoration(
                              hintText:
                                  '$_selectedCountry.localDigits-digit number',
                              hintStyle: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 13,
                              ),
                              prefixIcon: const Icon(
                                Icons.phone_outlined,
                                color: CrescoColors.primary,
                                size: 21,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 17,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(17),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDCE4F2),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(17),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDCE4F2),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(17),
                                borderSide: const BorderSide(
                                  color: CrescoColors.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFDCE4F2),
                        ),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: CrescoColors.primary,
                            size: 19,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'No password needed. CRESCO will verify your phone with a secure code.',
                              style: TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 12,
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
                      height: 55,
                      child: ElevatedButton(
                        onPressed:
                            _isSendingCode ? null : _continue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CrescoColors.primary,
                          disabledBackgroundColor:
                              CrescoColors.primary.withValues(
                            alpha: 0.65,
                          ),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                        child: _isSendingCode
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Continue',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 9),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 19,
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Private. Trusted. Connected.',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.7,
                      ),
                    ),

                    const SizedBox(height: 8),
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

// =============================================================================
// BACK BUTTON
// =============================================================================

class _BackButton extends StatelessWidget {
  const _BackButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFDCE4F2),
            ),
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF334155),
            size: 21,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// PHONE ARTWORK
// =============================================================================

class _PhoneArtwork extends StatelessWidget {
  const _PhoneArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 235,
      height: 175,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 145,
            height: 145,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  CrescoColors.primary.withValues(alpha: 0.14),
                  CrescoColors.secondary.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CrescoColors.primary.withValues(alpha: 0.12),
                width: 1.5,
              ),
            ),
          ),

          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CrescoColors.secondary.withValues(alpha: 0.12),
                width: 1.5,
              ),
            ),
          ),

          Container(
            width: 92,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFDCE4F2),
              ),
              boxShadow: [
                BoxShadow(
                  color: CrescoColors.primary.withValues(alpha: 0.12),
                  blurRadius: 25,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 56,
                height: 42,
                decoration: BoxDecoration(
                  gradient: CrescoColors.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.phone_rounded,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
          ),

          Positioned(
            right: 27,
            top: 30,
            child: Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFDCE4F2),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.verified_rounded,
                color: CrescoColors.success,
                size: 19,
              ),
            ),
          ),

          Positioned(
            left: 27,
            bottom: 28,
            child: Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFDCE4F2),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: CrescoColors.primary,
                size: 18,
              ),
            ),
          ),

          const Positioned(
            left: 36,
            top: 31,
            child: _Dot(size: 5),
          ),

          const Positioned(
            right: 29,
            bottom: 28,
            child: _Dot(size: 6),
          ),

          const Positioned(
            right: 12,
            top: 83,
            child: _Dot(size: 4),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// DECORATIVE DOT
// =============================================================================

class _Dot extends StatelessWidget {
  const _Dot({
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: CrescoColors.primary,
      ),
    );
  }
}

// =============================================================================
// PHONE COUNTRY
// =============================================================================

class PhoneCountry {
  const PhoneCountry({
    required this.name,
    required this.code,
    required this.localDigits,
    required this.flag,
  });

  final String name;
  final String code;
  final int localDigits;
  final String flag;
}

// =============================================================================
// PHONE VERIFICATION DATA
// =============================================================================

class PhoneVerificationData {
  const PhoneVerificationData({
    required this.phoneNumber,
    this.verificationId,
    this.confirmationResult,
    this.resendToken,
  });

  final String phoneNumber;

  /// Used by native Android/iOS phone authentication.
  final String? verificationId;

  /// Used by web phone authentication.
  final ConfirmationResult? confirmationResult;

  /// Used by native Android/iOS for optional SMS resend support.
  final int? resendToken;
}
