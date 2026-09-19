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

class _PhoneSignupScreenState extends State<PhoneSignupScreen> {
  final TextEditingController _phoneController = TextEditingController();

  CountryCode _selectedCountry = _countries.first;

  static const List<CountryCode> _countries = [
    CountryCode(
      flag: '🇳🇬',
      name: 'Nigeria',
      code: '+234',
      format: 'XXX XXX XXXX',
      maxDigits: 10,
    ),
    CountryCode(
      flag: '🇺🇸',
      name: 'United States',
      code: '+1',
      format: '(XXX) XXX-XXXX',
      maxDigits: 10,
    ),
    CountryCode(
      flag: '🇨🇦',
      name: 'Canada',
      code: '+1',
      format: '(XXX) XXX-XXXX',
      maxDigits: 10,
    ),
    CountryCode(
      flag: '🇬🇧',
      name: 'United Kingdom',
      code: '+44',
      format: 'XXXX XXX XXXX',
      maxDigits: 10,
    ),
    CountryCode(
      flag: '🇫🇷',
      name: 'France',
      code: '+33',
      format: 'X XX XX XX XX',
      maxDigits: 9,
    ),
    CountryCode(
      flag: '🇩🇪',
      name: 'Germany',
      code: '+49',
      format: 'XXX XXXXXXXX',
      maxDigits: 11,
    ),
    CountryCode(
      flag: '🇿🇦',
      name: 'South Africa',
      code: '+27',
      format: 'XX XXX XXXX',
      maxDigits: 9,
    ),
    CountryCode(
      flag: '🇬🇭',
      name: 'Ghana',
      code: '+233',
      format: 'XX XXX XXXX',
      maxDigits: 9,
    ),
    CountryCode(
      flag: '🇰🇪',
      name: 'Kenya',
      code: '+254',
      format: 'XXX XXX XXX',
      maxDigits: 9,
    ),
    CountryCode(
      flag: '🇦🇪',
      name: 'United Arab Emirates',
      code: '+971',
      format: 'XX XXX XXXX',
      maxDigits: 9,
    ),
    CountryCode(
      flag: '🇮🇳',
      name: 'India',
      code: '+91',
      format: 'XXXXX XXXXX',
      maxDigits: 10,
    ),
    CountryCode(
      flag: '🇦🇺',
      name: 'Australia',
      code: '+61',
      format: 'XXX XXX XXX',
      maxDigits: 9,
    ),
    CountryCode(
      flag: '🇯🇵',
      name: 'Japan',
      code: '+81',
      format: 'XX XXXX XXXX',
      maxDigits: 10,
    ),
    CountryCode(
      flag: '🇧🇷',
      name: 'Brazil',
      code: '+55',
      format: '(XX) XXXXX-XXXX',
      maxDigits: 11,
    ),
    CountryCode(
      flag: '🇳🇱',
      name: 'Netherlands',
      code: '+31',
      format: 'X XXXXXXXX',
      maxDigits: 9,
    ),
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _showCountryCodePicker() async {
    final selected = await showModalBottomSheet<CountryCode>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final height = MediaQuery.of(context).size.height * 0.65;

        return Container(
          height: height,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 18),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Select country',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      12,
                      4,
                      12,
                      20,
                    ),
                    itemCount: _countries.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final country = _countries[index];

                      final isSelected =
                          country.code == _selectedCountry.code &&
                          country.name == _selectedCountry.name;

                      return Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          tileColor: isSelected
                              ? CrescoColors.primary.withValues(
                                  alpha: 0.08,
                                )
                              : Colors.transparent,
                          leading: Text(
                            country.flag,
                            style: const TextStyle(
                              fontSize: 28,
                            ),
                          ),
                          title: Text(
                            country.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          subtitle: Text(
                            country.format,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                country.code,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 10),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: CrescoColors.primary,
                                ),
                              ],
                            ],
                          ),
                          onTap: () {
                            Navigator.of(context).pop(country);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedCountry = selected;
        _phoneController.clear();
      });
    }
  }

  String _formatPhoneNumber(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');

    final limited = digits.length > _selectedCountry.maxDigits
        ? digits.substring(0, _selectedCountry.maxDigits)
        : digits;

    switch (_selectedCountry.name) {
      case 'Nigeria':
        return _formatGroups(limited, [3, 3, 4]);

      case 'United States':
      case 'Canada':
        return _formatUsCanada(limited);

      case 'United Kingdom':
        return _formatGroups(limited, [4, 3, 3]);

      case 'France':
        return _formatGroups(limited, [1, 2, 2, 2, 2]);

      case 'Germany':
        return _formatGroups(limited, [3, 8]);

      case 'South Africa':
        return _formatGroups(limited, [2, 3, 4]);

      case 'Ghana':
        return _formatGroups(limited, [2, 3, 4]);

      case 'Kenya':
        return _formatGroups(limited, [3, 3, 3]);

      case 'United Arab Emirates':
        return _formatGroups(limited, [2, 3, 4]);

      case 'India':
        return _formatGroups(limited, [5, 5]);

      case 'Australia':
        return _formatGroups(limited, [3, 3, 3]);

      case 'Japan':
        return _formatGroups(limited, [2, 4, 4]);

      case 'Brazil':
        return _formatBrazil(limited);

      case 'Netherlands':
        return _formatGroups(limited, [1, 8]);

      default:
        return limited;
    }
  }

  String _formatGroups(String digits, List<int> groups) {
    final parts = <String>[];
    var position = 0;

    for (final groupLength in groups) {
      if (position >= digits.length) {
        break;
      }

      final end = (position + groupLength).clamp(
        0,
        digits.length,
      );

      parts.add(digits.substring(position, end));
      position = end;
    }

    return parts.join(' ');
  }

  String _formatUsCanada(String digits) {
    if (digits.isEmpty) {
      return '';
    }

    if (digits.length <= 3) {
      return '($digits';
    }

    if (digits.length <= 6) {
      return '(${digits.substring(0, 3)}) '
          '${digits.substring(3)}';
    }

    return '(${digits.substring(0, 3)}) '
        '${digits.substring(3, 6)}-'
        '${digits.substring(6)}';
  }

  String _formatBrazil(String digits) {
    if (digits.isEmpty) {
      return '';
    }

    if (digits.length <= 2) {
      return '($digits';
    }

    if (digits.length <= 7) {
      return '(${digits.substring(0, 2)}) '
          '${digits.substring(2)}';
    }

    return '(${digits.substring(0, 2)}) '
        '${digits.substring(2, 7)}-'
        '${digits.substring(7)}';
  }

  void _onPhoneChanged(String value) {
    final formatted = _formatPhoneNumber(value);

    if (formatted != value) {
      _phoneController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(
          offset: formatted.length,
        ),
      );
    }
  }

  void _continue() {
    final digits = _phoneController.text.replaceAll(
      RegExp(r'\D'),
      '',
    );

    if (digits.length != _selectedCountry.maxDigits) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Enter a valid ${_selectedCountry.name} phone number.',
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Phone verification for ${_selectedCountry.code} '
          'will be connected shortly.',
        ),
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
              padding: const EdgeInsets.fromLTRB(
                24,
                20,
                24,
                28,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => context.go('/auth'),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const Spacer(),
                        const CrescoBrand(
                          compact: true,
                        ),
                        const Spacer(),
                        const SizedBox(width: 48),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // Restored previous phone design artwork.
                    const _PhoneArtwork(),

                    const SizedBox(height: 28),

                    const Text(
                      'Continue with Phone',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.7,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Enter your phone number and we’ll use it '
                      'to verify your account.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: Color(0xFF64748B),
                      ),
                    ),

                    const SizedBox(height: 28),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x140F172A),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: _showCountryCodePicker,
                            borderRadius:
                                const BorderRadius.horizontal(
                              left: Radius.circular(18),
                            ),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 18,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _selectedCountry.flag,
                                    style: const TextStyle(
                                      fontSize: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    _selectedCountry.code,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  const Icon(
                                    Icons
                                        .keyboard_arrow_down_rounded,
                                    size: 20,
                                    color: Color(0xFF64748B),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          Container(
                            width: 1,
                            height: 30,
                            color: const Color(0xFFE2E8F0),
                          ),

                          Expanded(
                            child: TextField(
                              controller: _phoneController,
                              keyboardType:
                                  TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9()\-\s]'),
                                ),
                              ],
                              onChanged: _onPhoneChanged,
                              decoration: InputDecoration(
                                hintText:
                                    _selectedCountry.format,
                                hintStyle: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                ),
                                border: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      'No password needed. CRESCO will verify your '
                      'phone with a secure code.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: Color(0xFF64748B),
                      ),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient:
                              CrescoColors.brandGradient,
                          borderRadius:
                              BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x332563EB),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _continue,
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.transparent,
                            shadowColor:
                                Colors.transparent,
                            foregroundColor: Colors.white,
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Private. Trusted. Connected.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.7,
                        color: Color(0xFF64748B),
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

class CountryCode {
  const CountryCode({
    required this.flag,
    required this.name,
    required this.code,
    required this.format,
    required this.maxDigits,
  });

  final String flag;
  final String name;
  final String code;
  final String format;
  final int maxDigits;
}

/// Restored artwork style from the earlier phone screen.
class _PhoneArtwork extends StatelessWidget {
  const _PhoneArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  CrescoColors.primary.withValues(
                    alpha: 0.18,
                  ),
                  CrescoColors.primary.withValues(
                    alpha: 0.0,
                  ),
                ],
              ),
            ),
          ),

          // Main communication core.
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: CrescoColors.brandGradient,
              boxShadow: [
                BoxShadow(
                  color: CrescoColors.primary.withValues(
                    alpha: 0.25,
                  ),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.phone_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),

          // Left message/check bubble.
          Positioned(
            left: 4,
            top: 34,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A0F172A),
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: CrescoColors.primary,
                size: 23,
              ),
            ),
          ),

          // Right security bubble.
          Positioned(
            right: 4,
            top: 22,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A0F172A),
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.lock_rounded,
                color: CrescoColors.secondary,
                size: 21,
              ),
            ),
          ),

          // Trust badge.
          Positioned(
            right: 24,
            bottom: 16,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A0F172A),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.verified_rounded,
                color: CrescoColors.success,
                size: 17,
              ),
            ),
          ),

          const Positioned(
            left: 30,
            bottom: 20,
            child: _GlowDot(size: 7),
          ),

          const Positioned(
            right: 12,
            top: 2,
            child: _GlowDot(size: 6),
          ),

          const Positioned(
            left: 70,
            top: 5,
            child: _GlowDot(size: 5),
          ),
        ],
      ),
    );
  }
}

class _GlowDot extends StatelessWidget {
  const _GlowDot({
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: CrescoColors.primary.withValues(
          alpha: 0.55,
        ),
        boxShadow: [
          BoxShadow(
            color: CrescoColors.primary.withValues(
              alpha: 0.25,
            ),
            blurRadius: 10,
          ),
        ],
      ),
    );
  }
}