import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';
import '../../data/services/cresco_profile_service.dart';

class AccountSetupScreen extends StatefulWidget {
  const AccountSetupScreen({
    super.key,
  });

  @override
  State<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends State<AccountSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();

  final CrescoProfileService _profileService =
      CrescoProfileService.instance;

  DateTime? _dateOfBirth;
  bool _isLoading = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select your date of birth',
    );

    if (selectedDate != null) {
      setState(() {
        _dateOfBirth = selectedDate;
      });
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your date of birth.'),
        ),
      );

      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;

    // Diagnostic logging only.
    debugPrint('========== CRESCO ACCOUNT SETUP DEBUG ==========');
    debugPrint('Firebase currentUser: $currentUser');
    debugPrint('Firebase UID: ${currentUser?.uid}');
    debugPrint('Firebase email: ${currentUser?.email}');
    debugPrint('Firebase phone: ${currentUser?.phoneNumber}');
    debugPrint('Firebase email verified: ${currentUser?.emailVerified}');
    debugPrint('=================================================');

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your authentication session could not be found. Please sign in again.',
          ),
        ),
      );

      if (mounted) {
        context.go('/auth');
      }

      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final crescoId = await _profileService.createProfile(
        user: currentUser,
        displayName: _displayNameController.text,
        dateOfBirth: _dateOfBirth!,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your CRESCO ID has been created: $crescoId',
          ),
        ),
      );

      /*
       * The full guardian flow for child/teen accounts will be connected
       * before production release.
       *
       * For now, we continue into the main application after the profile
       * has successfully been created in Firestore.
       */
      await Future<void>.delayed(
        const Duration(milliseconds: 700),
      );

      if (!mounted) return;

      context.go(
  '/auth/account-complete',
  extra: crescoId,
);
    } on FirebaseException catch (error, stackTrace) {
      debugPrint('========== FIREBASE EXCEPTION ==========');
      debugPrint('Firebase error code: ${error.code}');
      debugPrint('Firebase error message: ${error.message}');
      debugPrint('Firebase error plugin: ${error.plugin}');
      debugPrint('Firebase stack trace: $stackTrace');
      debugPrint('=========================================');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _friendlyFirestoreError(error),
          ),
        ),
      );
    } on StateError catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'We could not create your CRESCO account. Please try again.',
          ),
        ),
      );
    }
  }

  String _friendlyFirestoreError(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'CRESCO could not save your account because Firestore permissions blocked the request.';

      case 'unavailable':
        return 'CRESCO could not reach Firebase. Check your internet connection and try again.';

      case 'network-request-failed':
        return 'A network error occurred. Please check your connection and try again.';

      default:
        return error.message ??
            'We could not save your CRESCO account. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFE8EEFC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                24,
                24,
                24,
                32,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 56,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.center,
                        child: CrescoBrand(
                          compact: true,
                        ),
                      ),

                      const SizedBox(height: 32),

                      _buildProgressIndicator(),

                      const SizedBox(height: 32),

                      Text(
                        'Create your CRESCO account',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: CrescoColors.lightTextPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Set up the identity you will use across CRESCO Message.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: CrescoColors.lightTextSecondary,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 32),

                      _buildProfileCard(),

                      const SizedBox(height: 20),

                      _buildDateOfBirthCard(),

                      const SizedBox(height: 16),

                      _buildPrivacyNote(),

                      const SizedBox(height: 28),

                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _continue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CrescoColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                CrescoColors.primary.withValues(
                              alpha: 0.55,
                            ),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text(
                                  'Create account',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'Private. Trusted. Connected.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: CrescoColors.lightTextTertiary,
                          letterSpacing: 0.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: CrescoColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: CrescoColors.lightBorder,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: CrescoColors.lightBorder,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Account setup',
            style: TextStyle(
              color: CrescoColors.lightTextSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CrescoColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              _SetupIcon(
                icon: Icons.person_outline_rounded,
              ),
              SizedBox(width: 12),
              Text(
                'Your profile',
                style: TextStyle(
                  color: CrescoColors.lightTextPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _displayNameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Display name',
              hintText: 'What should people see?',
              prefixIcon: const Icon(
                Icons.badge_outlined,
                color: CrescoColors.lightTextSecondary,
              ),
              filled: true,
              fillColor: CrescoColors.lightSurfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: CrescoColors.primary,
                  width: 1.5,
                ),
              ),
            ),
            validator: (value) {
              final name = value?.trim() ?? '';

              if (name.isEmpty) {
                return 'Enter a display name.';
              }

              if (name.length < 2) {
                return 'Display name must be at least 2 characters.';
              }

              if (name.length > 40) {
                return 'Display name must be 40 characters or less.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateOfBirthCard() {
    return InkWell(
      onTap: _selectDateOfBirth,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: CrescoColors.lightBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const _SetupIcon(
              icon: Icons.cake_outlined,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Date of birth',
                    style: TextStyle(
                      color: CrescoColors.lightTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _dateOfBirth == null
                        ? 'Used for age-aware safety'
                        : _formatDate(_dateOfBirth!),
                    style: const TextStyle(
                      color: CrescoColors.lightTextSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: CrescoColors.lightTextTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CrescoColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: CrescoColors.primary.withValues(alpha: 0.12),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_outlined,
            color: CrescoColors.primary,
            size: 22,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your date of birth helps CRESCO apply age-aware safety '
              'controls. It is not your public profile information.',
              style: TextStyle(
                color: CrescoColors.lightTextSecondary,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupIcon extends StatelessWidget {
  const _SetupIcon({
    required this.icon,
  });

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: CrescoColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: CrescoColors.primary,
        size: 22,
      ),
    );
  }
}