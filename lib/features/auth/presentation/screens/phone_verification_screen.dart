import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_colors.dart';
import 'phone_signup_screen.dart';

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({
    super.key,
    required this.verificationData,
  });

  final PhoneVerificationData verificationData;

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState
    extends State<PhoneVerificationScreen> {
  final TextEditingController _codeController =
      TextEditingController();

  bool _isVerifying = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String get _maskedPhoneNumber {
    final phone = widget.verificationData.phoneNumber;

    if (phone.length <= 4) {
      return phone;
    }

    final visiblePart = phone.substring(phone.length - 4);

    return '•••• $visiblePart';
  }

  Future<void> _verifyCode() async {
    if (_isVerifying) {
      return;
    }

    final code = _codeController.text.trim();

    if (code.length != 6) {
      _showMessage(
        'Please enter the 6-digit verification code.',
      );
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    try {
      final confirmationResult =
          widget.verificationData.confirmationResult;

      if (kIsWeb && confirmationResult != null) {
        await confirmationResult.confirm(code);
      } else {
        final verificationId =
            widget.verificationData.verificationId;

        if (verificationId == null ||
            verificationId.isEmpty) {
          throw FirebaseAuthException(
            code: 'missing-verification-id',
            message:
                'The phone verification session has expired. Please request a new code.',
          );
        }

        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: code,
        );

        await FirebaseAuth.instance.signInWithCredential(
          credential,
        );
      }

      if (!mounted) {
        return;
      }

      context.go('/auth/account-setup');
    } on FirebaseAuthException catch (error) {
      if (!mounted) {
        return;
      }

      _showFirebaseError(error);
    } catch (error) {
      if (!mounted) {
        return;
      }

      _showMessage(
        'We could not verify the code. Please try again.',
      );

      debugPrint(
        'Phone verification error: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  void _showFirebaseError(FirebaseAuthException error) {
    final String message;

    switch (error.code) {
      case 'invalid-verification-code':
        message =
            'The verification code is incorrect. Please check the code and try again.';
        break;

      case 'code-expired':
        message =
            'This verification code has expired. Please request a new one.';
        break;

      case 'session-expired':
        message =
            'This verification session has expired. Please start again.';
        break;

      case 'invalid-verification-id':
        message =
            'This verification session is no longer valid. Please start again.';
        break;

      case 'too-many-requests':
        message =
            'Too many verification attempts. Please wait and try again later.';
        break;

      case 'network-request-failed':
        message =
            'A network error occurred. Please check your connection.';
        break;

      default:
        message = error.message ??
            'We could not verify the code. Please try again.';
    }

    debugPrint(
      'Firebase phone verification error: '
      '${error.code} — ${error.message}',
    );

    _showMessage(message);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _isVerifying
              ? null
              : () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              24,
              16,
              24,
              32,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 500,
              ),
              child: Column(
                children: <Widget>[
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: CrescoColors.brandGradient,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: CrescoColors.primary.withValues(
                            alpha: 0.20,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.mark_email_read_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Verify your phone',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Enter the 6-digit code sent to',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _maskedPhoneNumber,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: CrescoColors.primary,
                    ),
                  ),
                  const SizedBox(height: 34),
                  TextField(
                    controller: _codeController,
                    enabled: !_isVerifying,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    autofocus: true,
                    onSubmitted: (_) => _verifyCode(),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '000000',
                      hintStyle: TextStyle(
                        color: colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.45),
                        letterSpacing: 8,
                      ),
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: CrescoColors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 8,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed:
                          _isVerifying ? null : _verifyCode,
                      style: FilledButton.styleFrom(
                        backgroundColor: CrescoColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isVerifying
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Verify phone number',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: _isVerifying
                        ? null
                        : () => context.pop(),
                    child: const Text(
                      'Change phone number',
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Private. Trusted. Connected.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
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
}