// lib/screens/onboarding_wizard_screen.dart
// Onboarding Wizard — Vibrant Trust Design System
// 5-step guided setup for new users.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/account_model.dart';

class OnboardingWizardScreen extends StatefulWidget {
  const OnboardingWizardScreen({super.key});

  @override
  State<OnboardingWizardScreen> createState() => _OnboardingWizardScreenState();
}

class _OnboardingWizardScreenState extends State<OnboardingWizardScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _customSafeBalanceController =
      TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _balanceFocus = FocusNode();

  int _currentStep = 0; // 0-indexed internally, displayed as 1-5
  String _name = '';
  double _balance = 0;
  double _safeBalance = 500000; // default Rp500K
  String? _selectedPersona;

  static const int _totalSteps = 5;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _balanceController.dispose();
    _customSafeBalanceController.dispose();
    _nameFocus.dispose();
    _balanceFocus.dispose();
    super.dispose();
  }

  // ─── Navigation ───

  void _goNext() {
    if (_currentStep < _totalSteps - 1) {
      // Validate current step before advancing
      if (!_validateCurrentStep()) return;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _goBack() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 1: // Step 2: Account Setup
        if (_name.trim().isEmpty) {
          _showSnack('Masukkan nama kamu.');
          _nameFocus.requestFocus();
          return false;
        }
        final rawBalance =
            _balanceController.text.replaceAll(RegExp(r'[^0-9]'), '');
        if (rawBalance.isEmpty || double.tryParse(rawBalance) == 0) {
          _showSnack('Masukkan saldo awal.');
          _balanceFocus.requestFocus();
          return false;
        }
        return true;
      case 3: // Step 4: Persona
        if (_selectedPersona == null) {
          _showSnack('Pilih gaya keuangan kamu.');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(fontFamily: 'Hanken Grotesk',)),
        backgroundColor: AppTokens.statusCaution,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
        ),
      ),
    );
  }

  // ─── Complete ───

  Future<void> _completeOnboarding() async {
    final settingsBox = Hive.box('settings');
    final accountBox = Hive.box<Account>('accounts');

    // Create default account with user's balance
    final newAccount = Account(
      id: const Uuid().v4(),
      userId: 'default_user',
      namaAkun: 'Dompet Utama',
      tipeAkun: 'Cash',
      saldoAwal: _balance,
      saldoSaatIni: _balance,
      createdAt: DateTime.now(),
      accountType: 'cash',
      icon: 'account_balance_wallet',
    );
    await accountBox.put(newAccount.id, newAccount);

    // Save settings
    await settingsBox.put('defaultAccountId', newAccount.id);
    await settingsBox.put('defaultIncomeAccountId', newAccount.id);
    await settingsBox.put('userName', _name.trim());
    await settingsBox.put('safeBalanceTarget', _safeBalance);
    await settingsBox.put('user_persona_confirmed', _selectedPersona);
    await settingsBox.put('hasCompletedOnboarding', true);
    await settingsBox.put('hasCompletedAccountOnboarding', true);
    await settingsBox.put('hasCompletedCategoryOnboarding', true);

    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.surface,
      body: SafeArea(
        child: Column(
          children: [
            // ─── Top Bar: Step Indicator + Back ───
            _buildTopBar(),
            // ─── Page Content ───
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  setState(() => _currentStep = page);
                },
                children: [
                  _buildStep1Welcome(),
                  _buildStep2AccountSetup(),
                  _buildStep3SafeBalance(),
                  _buildStep4Persona(),
                  _buildStep5Ready(),
                ],
              ),
            ),
            // ─── Footer Button ───
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // ─── Top Bar ───

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        children: [
          Row(
            children: [
              // Back button — hidden on step 1
              SizedBox(
                width: 48,
                height: 48,
                child: _currentStep > 0
                    ? IconButton(
                        onPressed: _goBack,
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppTokens.onSurface,
                          size: 20,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppTokens.surfaceContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusMd),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const Spacer(),
              // Step label
              Text(
                'Step ${_currentStep + 1} of $_totalSteps',
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.outline,
                  letterSpacing: 0.05,
                ),
              ),
              const Spacer(),
              const SizedBox(width: 48), // Balance the row
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / _totalSteps,
              minHeight: 6,
              backgroundColor: AppTokens.surfaceVariant,
              valueColor: const AlwaysStoppedAnimation(AppTokens.primary),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Footer ───

  String get _footerLabel {
    switch (_currentStep) {
      case 0:
        return 'Get Started';
      case 1:
        return 'Continue';
      case 2:
        return 'Continue';
      case 3:
        return 'Continue';
      case 4:
        return "Let's Go!";
      default:
        return 'Continue';
    }
  }

  IconData? get _footerIcon {
    if (_currentStep == 4) return Icons.rocket_launch_rounded;
    return null;
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: _goNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTokens.primary,
            foregroundColor: AppTokens.onPrimary,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _footerLabel,
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_footerIcon != null) ...[
                const SizedBox(width: 8),
                Icon(_footerIcon, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ==================== STEP 1: Welcome ====================

  Widget _buildStep1Welcome() {
    return SingleChildScrollView(
      padding:
          const EdgeInsets.symmetric(horizontal: AppTokens.containerMargin),
      child: Column(
        children: [
          const SizedBox(height: 48),
          // Illustration placeholder (rounded-3xl)
          Container(
            width: double.infinity,
            height: 220,
            decoration: BoxDecoration(
              color: AppTokens.primaryFixed.withAlpha(80),
              borderRadius: BorderRadius.circular(24), // rounded-3xl
              border: Border.all(
                color: AppTokens.primaryFixed,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTokens.primary.withAlpha(26),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 44,
                      color: AppTokens.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Financial Zen',
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
          // Headline — display-financial-mobile
          Text(
            'Welcome to\nFinancial Zen.',
            textAlign: TextAlign.center,
            style: AppTypography.displayFinancialMobile.copyWith(
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          // Subtitle
          Text(
            'Take control of your money in just a few simple steps. We\'ll set everything up for you.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              color: AppTokens.outline,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  // ==================== STEP 2: Account Setup ====================

  Widget _buildStep2AccountSetup() {
    return SingleChildScrollView(
      padding:
          const EdgeInsets.symmetric(horizontal: AppTokens.containerMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          // Headline
          Text(
            "Let's get to\nknow you",
            style: AppTypography.displayFinancialMobile.copyWith(
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tell us a bit about yourself to personalize your experience.',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              color: AppTokens.outline,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),

          // Name label
          _buildFieldLabel('Your Name'),
          const SizedBox(height: 8),
          // Name input with person icon
          TextField(
            controller: _nameController,
            focusNode: _nameFocus,
            textCapitalization: TextCapitalization.words,
            onChanged: (val) => _name = val,
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTokens.onSurface,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. Rizky',
              prefixIcon: const Icon(
                Icons.person_outline_rounded,
                color: AppTokens.primary,
              ),
              filled: true,
              fillColor: AppTokens.surfaceContainer,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                borderSide:
                    const BorderSide(color: AppTokens.primary, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 28),

          // Balance label
          _buildFieldLabel('Starting Balance'),
          const SizedBox(height: 8),
          // Balance input with "Rp" prefix, display-financial style
          TextField(
            controller: _balanceController,
            focusNode: _balanceFocus,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              _RupiahInputFormatter(),
            ],
            onChanged: (val) {
              final raw = val.replaceAll(RegExp(r'[^0-9]'), '');
              _balance = double.tryParse(raw) ?? 0;
            },
            style: AppTypography.displayFinancialMobile.copyWith(
              color: AppTokens.onSurface,
              fontSize: 24,
            ),
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: AppTypography.displayFinancialMobile.copyWith(
                color: AppTokens.outlineVariant,
                fontSize: 24,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: Text(
                  'Rp',
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurfaceVariant,
                  ),
                ),
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              filled: true,
              fillColor: AppTokens.surfaceContainer,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                borderSide:
                    const BorderSide(color: AppTokens.primary, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'How much cash & savings do you have right now?',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 13,
              color: AppTokens.outline,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ==================== STEP 3: Safe Balance ====================

  Widget _buildStep3SafeBalance() {
    final presets = <_SafeBalancePreset>[
      _SafeBalancePreset(amount: 500000, label: 'Rp500K'),
      _SafeBalancePreset(amount: 1000000, label: 'Rp1M', recommended: true),
      _SafeBalancePreset(amount: 5000000, label: 'Rp5M'),
    ];

    final useCustom = !presets.any((p) => p.amount == _safeBalance);
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return SingleChildScrollView(
      padding:
          const EdgeInsets.symmetric(horizontal: AppTokens.containerMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          // Shield icon + headline
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTokens.statusSafe.withAlpha(26),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: AppTokens.statusSafe,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Safe Balance',
                  style: AppTypography.headlineLg.copyWith(
                    color: AppTokens.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Set a minimum balance threshold. We\'ll alert you when your balance drops below this amount.',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              color: AppTokens.outline,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),

          // Preset option cards
          ...presets.map((preset) => _buildPresetCard(preset, useCustom)),

          // Custom amount input
          const SizedBox(height: 20),
          _buildFieldLabel('Or enter a custom amount'),
          const SizedBox(height: 8),
          TextField(
            controller: _customSafeBalanceController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              _RupiahInputFormatter(),
            ],
            onChanged: (val) {
              final raw = val.replaceAll(RegExp(r'[^0-9]'), '');
              final parsed = double.tryParse(raw);
              if (parsed != null && parsed > 0) {
                setState(() => _safeBalance = parsed);
              }
            },
            style: TextStyle(fontFamily: 'JetBrains Mono',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTokens.onSurface,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. 2,500,000',
              hintStyle: TextStyle(fontFamily: 'JetBrains Mono',
                color: AppTokens.outlineVariant,
                fontSize: 14,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: Text(
                  'Rp',
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurfaceVariant,
                  ),
                ),
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              filled: true,
              fillColor: useCustom
                  ? AppTokens.primary.withAlpha(13)
                  : AppTokens.surfaceContainer,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                borderSide:
                    const BorderSide(color: AppTokens.primary, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 16),
          // Current selection summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTokens.statusSafe.withAlpha(18),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 18, color: AppTokens.statusSafe),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Safe balance set to ${formatCurrency.format(_safeBalance)}',
                    style: TextStyle(fontFamily: 'Hanken Grotesk',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTokens.statusSafe,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildPresetCard(_SafeBalancePreset preset, bool useCustom) {
    final isSelected = !useCustom && _safeBalance == preset.amount;
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _safeBalance = preset.amount;
            _customSafeBalanceController.clear();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTokens.primaryFixed.withAlpha(60)
                : AppTokens.surfaceWhite,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            border: Border.all(
              color: isSelected ? AppTokens.primary : AppTokens.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected ? AppTokens.cardShadow : null,
          ),
          child: Row(
            children: [
              // Amount
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatCurrency.format(preset.amount),
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color:
                            isSelected ? AppTokens.primary : AppTokens.onSurface,
                      ),
                    ),
                    if (preset.recommended) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTokens.statusSafe.withAlpha(30),
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusFull),
                        ),
                        child: Text(
                          'Recommended',
                          style: TextStyle(fontFamily: 'JetBrains Mono',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTokens.statusSafe,
                            letterSpacing: 0.05,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // check_circle when selected
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppTokens.primary,
                  size: 28,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== STEP 4: Persona Selection ====================

  Widget _buildStep4Persona() {
    final personas = <_PersonaData>[
      _PersonaData(
        id: 'genz',
        name: 'The Hustler',
        description: 'Fast-paced, always grinding. Track every hustle.',
        icon: Icons.bolt_rounded,
        color: AppTokens.tertiary,
      ),
      _PersonaData(
        id: 'ayah',
        name: 'The Balancer',
        description: 'Steady and balanced. Smart money, smart life.',
        icon: Icons.balance_rounded,
        color: AppTokens.primary,
      ),
      _PersonaData(
        id: 'ibu',
        name: 'The Guardian',
        description: 'Protective & savings-first. Every rupiah counts.',
        icon: Icons.savings_rounded,
        color: AppTokens.secondary,
      ),
    ];

    return SingleChildScrollView(
      padding:
          const EdgeInsets.symmetric(horizontal: AppTokens.containerMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          Text(
            'Your Financial\nStyle',
            style: AppTypography.displayFinancialMobile.copyWith(
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Insights and coaching will be tailored to match your style.',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              color: AppTokens.outline,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          // Persona cards
          ...personas.map((p) => _buildPersonaCard(p)),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildPersonaCard(_PersonaData persona) {
    final isSelected = _selectedPersona == persona.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedPersona = persona.id);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTokens.primaryFixed.withAlpha(50)
                : AppTokens.surfaceWhite,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            border: Border.all(
              color: isSelected ? AppTokens.primary : AppTokens.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected ? AppTokens.cardShadow : null,
          ),
          child: Row(
            children: [
              // Icon container
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: persona.color.withAlpha(30),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Icon(persona.icon, color: persona.color, size: 28),
              ),
              const SizedBox(width: 16),
              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      persona.name,
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppTokens.primary
                            : AppTokens.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      persona.description,
                      style: TextStyle(fontFamily: 'Hanken Grotesk',
                        fontSize: 14,
                        color: AppTokens.outline,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              // Selected indicator
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppTokens.primary,
                  size: 28,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== STEP 5: Ready ====================

  Widget _buildStep5Ready() {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    String personaLabel = 'Not set';
    if (_selectedPersona != null) {
      switch (_selectedPersona) {
        case 'genz':
          personaLabel = 'The Hustler';
          break;
        case 'ayah':
          personaLabel = 'The Balancer';
          break;
        case 'ibu':
          personaLabel = 'The Guardian';
          break;
      }
    }

    return SingleChildScrollView(
      padding:
          const EdgeInsets.symmetric(horizontal: AppTokens.containerMargin),
      child: Column(
        children: [
          const SizedBox(height: 64),
          // Check icon in green circle
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTokens.statusSafe.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 64,
              color: AppTokens.statusSafe,
            ),
          ),
          const SizedBox(height: 32),
          // Headline — display-financial-mobile
          Text(
            "You're all set!",
            textAlign: TextAlign.center,
            style: AppTypography.displayFinancialMobile.copyWith(
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Here\'s a quick summary before we begin.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              color: AppTokens.outline,
            ),
          ),
          const SizedBox(height: 36),
          // Summary card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTokens.cardPadding),
            decoration: BoxDecoration(
              color: AppTokens.surfaceWhite,
              borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              boxShadow: AppTokens.cardShadow,
            ),
            child: Column(
              children: [
                // Initial balance row
                _buildSummaryRow(
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: AppTokens.primary,
                  iconBg: AppTokens.primaryFixed.withAlpha(80),
                  label: 'Initial Balance',
                  value: formatCurrency.format(_balance),
                ),
                const SizedBox(height: 20),
                Container(height: 1, color: AppTokens.surfaceVariant),
                const SizedBox(height: 20),
                // Style row
                _buildSummaryRow(
                  icon: Icons.auto_awesome_rounded,
                  iconColor: AppTokens.tertiary,
                  iconBg: AppTokens.tertiaryFixed.withAlpha(80),
                  label: 'Financial Style',
                  value: personaLabel,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSummaryRow({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.outline,
                  letterSpacing: 0.05,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Helpers ───

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(fontFamily: 'JetBrains Mono',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTokens.onSurfaceVariant,
        letterSpacing: 0.05,
      ),
    );
  }
}

// ─── Data Classes ───

class _SafeBalancePreset {
  final double amount;
  final String label;
  final bool recommended;

  const _SafeBalancePreset({
    required this.amount,
    required this.label,
    this.recommended = false,
  });
}

class _PersonaData {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const _PersonaData({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
}

// ─── Input Formatter ───

class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();

    final number = int.parse(digits);
    final formatted = NumberFormat('#,##0', 'id_ID').format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
