// lib/screens/lock_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/biometric_service.dart';

/// Layar kunci aplikasi — muncul saat app lock aktif.
/// Mendukung autentikasi biometric dan fallback PIN 4 digit.
class LockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const LockScreen({super.key, required this.onUnlocked});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with SingleTickerProviderStateMixin {
  bool _showPinInput = false;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;
  bool _pinEnabled = false;
  String _pinInput = '';
  String _errorMessage = '';
  bool _isAuthenticating = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _initAuth();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _initAuth() async {
    final biometricAvail = await BiometricService.isBiometricAvailable();
    final biometricEn = await BiometricService.isBiometricEnabled();
    final pinEn = await BiometricService.isPinEnabled();

    setState(() {
      _biometricAvailable = biometricAvail;
      _biometricEnabled = biometricEn;
      _pinEnabled = pinEn;
    });

    // Auto-trigger biometric jika tersedia dan aktif
    if (_biometricEnabled && _biometricAvailable) {
      _authenticateBiometric();
    } else if (_pinEnabled) {
      setState(() => _showPinInput = true);
    }
  }

  Future<void> _authenticateBiometric() async {
    if (_isAuthenticating) return;
    setState(() {
      _isAuthenticating = true;
      _errorMessage = '';
    });

    final success = await BiometricService.authenticate();

    if (success) {
      HapticFeedback.lightImpact();
      widget.onUnlocked();
    } else {
      setState(() {
        _isAuthenticating = false;
        _errorMessage = 'Autentikasi gagal';
      });
      // Jika PIN juga aktif, tampilkan input PIN
      if (_pinEnabled) {
        setState(() => _showPinInput = true);
      }
    }
  }

  void _onPinDigit(String digit) {
    if (_pinInput.length >= 4) return;
    HapticFeedback.lightImpact();

    setState(() {
      _pinInput += digit;
      _errorMessage = '';
    });

    if (_pinInput.length == 4) {
      _verifyPin();
    }
  }

  void _onPinDelete() {
    if (_pinInput.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _pinInput = _pinInput.substring(0, _pinInput.length - 1);
    });
  }

  Future<void> _verifyPin() async {
    final success = await BiometricService.verifyPin(_pinInput);
    if (success) {
      HapticFeedback.mediumImpact();
      widget.onUnlocked();
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _pinInput = '';
        _errorMessage = 'PIN salah, coba lagi';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            // Logo + App Name
            _buildLogo(theme, isDark),
            const SizedBox(height: 16),
            Text(
              'Catat Uang',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 48),

            // Fingerprint icon / PIN input
            if (!_showPinInput && _biometricEnabled) ...[
              _buildBiometricPrompt(theme, isDark),
            ] else if (_pinEnabled) ...[
              _buildPinInput(theme, isDark),
            ] else ...[
              const Text('Tidak ada metode kunci yang aktif'),
            ],

            const Spacer(flex: 3),

            // Switch ke PIN / Biometric
            _buildBottomActions(theme),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(ThemeData theme, bool isDark) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        Icons.account_balance_wallet,
        size: 40,
        color: theme.primaryColor,
      ),
    );
  }

  Widget _buildBiometricPrompt(ThemeData theme, bool isDark) {
    return Column(
      children: [
        ScaleTransition(
          scale: _pulseAnimation,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.primaryColor.withOpacity(0.1),
              border: Border.all(
                color: theme.primaryColor.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.fingerprint,
              size: 56,
              color: theme.primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Sentuh sensor untuk membuka',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        if (_errorMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            _errorMessage,
            style: TextStyle(color: theme.colorScheme.error, fontSize: 14),
          ),
        ],
        const SizedBox(height: 24),
        TextButton.icon(
          onPressed: _authenticateBiometric,
          icon: const Icon(Icons.refresh),
          label: const Text('Coba lagi'),
        ),
      ],
    );
  }

  Widget _buildPinInput(ThemeData theme, bool isDark) {
    return Column(
      children: [
        Text(
          'Masukkan PIN',
          style: theme.textTheme.titleMedium?.copyWith(
            color: isDark ? Colors.white : Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 24),
        // PIN dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final filled = index < _pinInput.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 12),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled
                    ? theme.primaryColor
                    : (isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                border: Border.all(
                  color: filled
                      ? theme.primaryColor
                      : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
                  width: 2,
                ),
              ),
            );
          }),
        ),
        if (_errorMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            _errorMessage,
            style: TextStyle(color: theme.colorScheme.error, fontSize: 14),
          ),
        ],
        const SizedBox(height: 32),
        // Numpad
        _buildNumpad(theme, isDark),
      ],
    );
  }

  Widget _buildNumpad(ThemeData theme, bool isDark) {
    final digits = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'del'],
    ];

    return Column(
      children: digits.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: row.map((key) {
              if (key.isEmpty) return const SizedBox(width: 72);
              if (key == 'del') {
                return SizedBox(
                  width: 72,
                  height: 56,
                  child: IconButton(
                    onPressed: _onPinDelete,
                    icon: Icon(
                      Icons.backspace_outlined,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Material(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(28),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: () => _onPinDigit(key),
                      child: Center(
                        child: Text(
                          key,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomActions(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_biometricEnabled && _pinEnabled) ...[
          if (_showPinInput)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _showPinInput = false;
                  _pinInput = '';
                  _errorMessage = '';
                });
                _authenticateBiometric();
              },
              icon: const Icon(Icons.fingerprint),
              label: const Text('Gunakan Biometric'),
            )
          else
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _showPinInput = true;
                  _errorMessage = '';
                });
              },
              icon: const Icon(Icons.pin),
              label: const Text('Gunakan PIN'),
            ),
        ],
      ],
    );
  }
}
