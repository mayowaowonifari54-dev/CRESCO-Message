import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';
import '../../data/services/cresco_profile_service.dart';
import '../../../../core/services/app_auth_state.dart';

class AccountSetupScreen extends StatefulWidget {
  const AccountSetupScreen({super.key});

  @override
  State<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends State<AccountSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();

  final CrescoProfileService _profileService = CrescoProfileService.instance;

  DateTime? _dateOfBirth;
  bool _isLoading = false;
  bool _privacyAcknowledged = false;

  int _currentStep = 0;

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 18),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select your date of birth',
    );

    if (selectedDate != null && mounted) {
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

  void _nextStep() {
    if (_currentStep == 0) {
      if (!_formKey.currentState!.validate()) {
        return;
      }
    }

    if (_currentStep == 1 && _dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your date of birth.')),
      );
      return;
    }

    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0 && !_isLoading) {
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _continue() async {
    if (_currentStep != 2) {
      return;
    }

    if (_dateOfBirth == null) {
      setState(() {
        _currentStep = 1;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your date of birth.')),
      );
      return;
    }

    if (!_privacyAcknowledged) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please confirm that you understand the privacy information.',
          ),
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
            'Your authentication session could not be found. '
            'Please sign in again.',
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
        displayName: _displayNameController.text.trim(),
        dateOfBirth: _dateOfBirth!,
      );
      await AppAuthState.instance.refresh();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Your CRESCO ID has been created: $crescoId')),
      );

      // Guardian verification is not implemented by this screen.
      // Add and test that flow before production release.
      await Future<void>.delayed(const Duration(milliseconds: 700));

      if (!mounted) return;

      context.go('/auth/account-complete', extra: crescoId);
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyFirestoreError(error))));
    } on StateError catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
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
        return 'CRESCO could not save your account because Firestore '
            'permissions blocked the request.';

      case 'unavailable':
        return 'CRESCO could not reach Firebase. Check your internet '
            'connection and try again.';

      case 'network-request-failed':
        return 'A network error occurred. Please check your connection '
            'and try again.';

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
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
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
                        child: CrescoBrand(compact: true),
                      ),

                      const SizedBox(height: 32),

                      _buildProgressIndicator(),

                      const SizedBox(height: 28),

                      Text(
                        _stepTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: CrescoColors.lightTextPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        _stepDescription,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: CrescoColors.lightTextSecondary,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 28),

                      if (_currentStep == 0) ...[
                        _buildProfileCard(),
                        const SizedBox(height: 16),
                        _buildStepInfo(
                          icon: Icons.fingerprint_rounded,
                          title: 'Your CRESCO ID',
                          message:
                              'CRESCO will generate your unique ID '
                              'when your account is created.',
                        ),
                      ],

                      if (_currentStep == 1) ...[
                        _buildDateOfBirthCard(),
                        const SizedBox(height: 16),
                        _buildPrivacyNote(),
                        const SizedBox(height: 16),
                        _buildStepInfo(
                          icon: Icons.verified_user_outlined,
                          title: 'Age-aware safety',
                          message:
                              'Your date of birth helps CRESCO determine '
                              'which age-related safety protections may '
                              'apply. Guardian verification is not yet '
                              'completed by this setup screen.',
                        ),
                      ],

                      if (_currentStep == 2) ...[
                        _buildSafetyAndPrivacyCard(),
                        const SizedBox(height: 16),
                        _buildPrivacyAcknowledgement(),
                      ],

                      const SizedBox(height: 28),

                      if (_currentStep > 0) ...[
                        SizedBox(
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _previousStep,
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Back'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: CrescoColors.primary,
                              side: const BorderSide(
                                color: CrescoColors.primary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : _currentStep == 2
                              ? _continue
                              : _nextStep,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CrescoColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: CrescoColors.primary
                                .withValues(alpha: 0.55),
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
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  _currentStep == 2
                                      ? 'Create account'
                                      : 'Continue',
                                  style: const TextStyle(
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

  String get _stepTitle {
    switch (_currentStep) {
      case 0:
        return 'Your CRESCO profile';
      case 1:
        return 'A little about your age';
      case 2:
        return 'Safety and privacy';
      default:
        return 'Create your CRESCO account';
    }
  }

  String get _stepDescription {
    switch (_currentStep) {
      case 0:
        return 'Choose the name people will see when they connect '
            'with you on CRESCO Message.';
      case 1:
        return 'When is your birthday? This helps us plan '
            'age-aware safety protections.';
      case 2:
        return 'Review how your profile information will be used '
            'before you create your account.';
      default:
        return '';
    }
  }

  Widget _buildProgressIndicator() {
    final labels = ['Profile', 'Your age', 'Safety'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: List.generate(3, (index) {
            final isActive = index <= _currentStep;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 2 ? 0 : 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 5,
                  decoration: BoxDecoration(
                    color: isActive
                        ? CrescoColors.primary
                        : CrescoColors.lightBorder,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(3, (index) {
            final isActive = index == _currentStep;

            return Expanded(
              child: Text(
                labels[index],
                textAlign: index == 0
                    ? TextAlign.left
                    : index == 1
                    ? TextAlign.center
                    : TextAlign.right,
                style: TextStyle(
                  color: isActive
                      ? CrescoColors.primary
                      : CrescoColors.lightTextTertiary,
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              _SetupIcon(icon: Icons.person_outline_rounded),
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
            textInputAction: TextInputAction.done,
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
        decoration: _cardDecoration(),
        child: Row(
          children: [
            const _SetupIcon(icon: Icons.cake_outlined),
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
                        ? 'Select your birthday'
                        : _formatDate(_dateOfBirth!),
                    style: const TextStyle(
                      color: CrescoColors.lightTextSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap to choose a date',
                    style: TextStyle(
                      color: CrescoColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.calendar_month_outlined,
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
        border: Border.all(color: CrescoColors.primary.withValues(alpha: 0.12)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: CrescoColors.primary, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your date of birth is used for age-aware safety. '
              'It is not intended to be public profile information.',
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

  Widget _buildStepInfo({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CrescoColors.lightBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: CrescoColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: CrescoColors.lightTextPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(
                    color: CrescoColors.lightTextSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyAndPrivacyCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              _SetupIcon(icon: Icons.shield_outlined),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Before you join',
                  style: TextStyle(
                    color: CrescoColors.lightTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildReviewItem(
            icon: Icons.badge_outlined,
            title: 'Your display name',
            detail: _displayNameController.text.trim(),
          ),
          const Divider(height: 28),
          _buildReviewItem(
            icon: Icons.cake_outlined,
            title: 'Date of birth',
            detail: _dateOfBirth == null
                ? 'Not selected'
                : _formatDate(_dateOfBirth!),
          ),
          const Divider(height: 28),
          _buildReviewItem(
            icon: Icons.lock_outline_rounded,
            title: 'Personal information',
            detail:
                'Your date of birth is not intended to be public '
                'profile information.',
          ),
          const Divider(height: 28),
          _buildReviewItem(
            icon: Icons.family_restroom_outlined,
            title: 'Age-aware protections',
            detail:
                'Some safety protections may depend on your age. '
                'Guardian verification must be implemented separately '
                'where required.',
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem({
    required IconData icon,
    required String title,
    required String detail,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: CrescoColors.primary, size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: CrescoColors.lightTextPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                detail,
                style: const TextStyle(
                  color: CrescoColors.lightTextSecondary,
                  height: 1.45,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyAcknowledgement() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _privacyAcknowledged
              ? CrescoColors.primary
              : CrescoColors.lightBorder,
        ),
      ),
      child: CheckboxListTile(
        value: _privacyAcknowledged,
        onChanged: _isLoading
            ? null
            : (value) {
                setState(() {
                  _privacyAcknowledged = value ?? false;
                });
              },
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        activeColor: CrescoColors.primary,
        title: const Text(
          'I understand',
          style: TextStyle(
            color: CrescoColors.lightTextPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: const Text(
          'I have reviewed the information above and understand '
          'that CRESCO uses my date of birth to support age-aware '
          'safety protections.',
          style: TextStyle(
            color: CrescoColors.lightTextSecondary,
            fontSize: 13,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: CrescoColors.lightBorder),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}

class _SetupIcon extends StatelessWidget {
  const _SetupIcon({required this.icon});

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
      child: Icon(icon, color: CrescoColors.primary, size: 22),
    );
  }
}
