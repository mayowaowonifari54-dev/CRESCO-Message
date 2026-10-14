import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class AccountCompleteScreen extends StatefulWidget {
  const AccountCompleteScreen({super.key, required this.crescoId});

  final String crescoId;

  @override
  State<AccountCompleteScreen> createState() => _AccountCompleteScreenState();
}

class _AccountCompleteScreenState extends State<AccountCompleteScreen> {
  final ScrollController _scrollController = ScrollController();

  bool _copied = false;

  Future<void> _copyCrescoId() async {
    await Clipboard.setData(ClipboardData(text: widget.crescoId));

    if (!mounted) return;

    setState(() {
      _copied = true;
    });

    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _copied = false;
    });
  }

  void _continue() {
    context.go('/home');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: CrescoColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable content.
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    thickness: 6,
                    radius: const Radius.circular(12),
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Official CRESCO branding.
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 22,
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF101B3D),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const CrescoBrand(
                                  compact: true,
                                  showMotto: true,
                                ),
                              ),

                              const SizedBox(height: 28),

                              Center(
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: CrescoColors.success.withValues(
                                      alpha: 0.12,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_circle_rounded,
                                    color: CrescoColors.success,
                                    size: 48,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              Text(
                                'Your CRESCO account is ready',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: CrescoColors.lightTextPrimary,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                'Your account has been created '
                                'successfully. This is your permanent '
                                'CRESCO identity.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: CrescoColors.lightTextSecondary,
                                  height: 1.5,
                                ),
                              ),

                              const SizedBox(height: 24),

                              // CRESCO ID card.
                              Container(
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: CrescoColors.lightSurface,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: CrescoColors.lightBorder,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'YOUR CRESCO ID',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color:
                                                CrescoColors.lightTextTertiary,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.4,
                                          ),
                                    ),

                                    const SizedBox(height: 14),

                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: CrescoColors.brandGradient,
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                widget.crescoId,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 1.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: _copyCrescoId,
                                            tooltip: 'Copy CRESCO ID',
                                            icon: Icon(
                                              _copied
                                                  ? Icons.check_rounded
                                                  : Icons.copy_rounded,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 14),

                                    Text(
                                      _copied
                                          ? 'CRESCO ID copied'
                                          : 'You can share this ID with '
                                                'people you trust.',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: _copied
                                                ? CrescoColors.success
                                                : CrescoColors
                                                      .lightTextSecondary,
                                            fontWeight: _copied
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                          ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Privacy information.
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: CrescoColors.info.withValues(
                                    alpha: 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: CrescoColors.info.withValues(
                                      alpha: 0.18,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.shield_outlined,
                                      color: CrescoColors.info,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Your CRESCO ID is different '
                                        'from your phone number or '
                                        'email address. You can use it '
                                        'to connect without unnecessarily '
                                        'exposing your private contact '
                                        'details.',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color:
                                                  CrescoColors.lightTextPrimary,
                                              height: 1.5,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Fixed bottom action: remains visible while content scrolls.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
              decoration: BoxDecoration(
                color: CrescoColors.lightBackground,
                border: Border(
                  top: BorderSide(color: CrescoColors.lightBorder),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 54,
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: CrescoColors.brandGradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ElevatedButton(
                            onPressed: _continue,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Continue to CRESCO',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Icon(Icons.arrow_forward_rounded, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Your CRESCO ID stays with your account, '
                        'even when you change devices.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: CrescoColors.lightTextTertiary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
