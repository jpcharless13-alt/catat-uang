// lib/widgets/calculator_input.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Widget kalkulator input untuk nominal transaksi.
/// User ketik angka langsung di kalkulator, bukan keyboard biasa.
/// Support operasi sederhana: +, -, x
class CalculatorInput extends StatefulWidget {
  final TextEditingController controller;
  final String? labelText;
  final String? Function(String?)? validator;

  const CalculatorInput({
    super.key,
    required this.controller,
    this.labelText,
    this.validator,
  });

  @override
  State<CalculatorInput> createState() => _CalculatorInputState();
}

class _CalculatorInputState extends State<CalculatorInput> {
  String _display = '0';
  double? _firstOperand;
  String? _operator;
  bool _waitingForSecondOperand = false;
  bool _hasResult = false;

  final _formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    // Jika controller sudah punya nilai, parse itu
    if (widget.controller.text.isNotEmpty) {
      final existing = double.tryParse(widget.controller.text);
      if (existing != null && existing > 0) {
        _display = _formatCurrency.format(existing).replaceAll(',', '.');
      }
    }
  }

  void _onDigitPress(String digit) {
    setState(() {
      if (_hasResult) {
        // Setelah hasil (=), mulai baru
        _display = digit;
        _hasResult = false;
        _firstOperand = null;
        _operator = null;
      } else if (_waitingForSecondOperand) {
        _display = digit;
        _waitingForSecondOperand = false;
      } else {
        if (_display == '0') {
          _display = digit;
        } else {
          // Batasi panjang input
          if (_display.replaceAll('.', '').length >= 15) return;
          _display = _display + digit;
        }
      }
      _updateController();
    });
  }

  void _onDotPress() {
    setState(() {
      if (_hasResult) {
        _display = '0.';
        _hasResult = false;
        _firstOperand = null;
        _operator = null;
      } else if (_waitingForSecondOperand) {
        _display = '0.';
        _waitingForSecondOperand = false;
      } else if (!_display.contains('.')) {
        _display = '$_display.';
      }
      _updateController();
    });
  }

  void _onBackspace() {
    setState(() {
      if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
      }
      _updateController();
    });
  }

  void _onClear() {
    setState(() {
      _display = '0';
      _firstOperand = null;
      _operator = null;
      _waitingForSecondOperand = false;
      _hasResult = false;
      _updateController();
    });
  }

  void _onOperatorPress(String op) {
    setState(() {
      final currentValue = _parseDisplay();

      if (_firstOperand != null && !_waitingForSecondOperand && _operator != null) {
        // Hitung hasil sebelumnya
        final result = _calculate(_firstOperand!, currentValue, _operator!);
        _display = _formatResult(result);
        _firstOperand = result;
      } else {
        _firstOperand = currentValue;
      }

      _operator = op;
      _waitingForSecondOperand = true;
      _hasResult = false;
      _updateController();
    });
  }

  void _onEqualsPress() {
    setState(() {
      if (_firstOperand == null || _operator == null) return;

      final secondOperand = _parseDisplay();
      final result = _calculate(_firstOperand!, secondOperand, _operator!);

      _display = _formatResult(result);
      _firstOperand = null;
      _operator = null;
      _waitingForSecondOperand = false;
      _hasResult = true;
      _updateController();
    });
  }

  double _parseDisplay() {
    // Hapus titik ribuan, ganti koma desimal jika ada
    final cleaned = _display.replaceAll('.', '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  double _calculate(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case 'x':
        return a * b;
      default:
        return b;
    }
  }

  String _formatResult(double value) {
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return _formatCurrency.format(value).replaceAll(',', '.');
    }
    // Untuk hasil desimal
    return value.toStringAsFixed(2);
  }

  void _updateController() {
    final cleaned = _display.replaceAll('.', '');
    final value = double.tryParse(cleaned);
    if (value != null) {
      widget.controller.text = value.toStringAsFixed(0);
    }
  }

  void _onOk() {
    // Finalkan hasil dan tutup keyboard kalkulator jika perlu
    if (_firstOperand != null && _operator != null) {
      _onEqualsPress();
    }
    // Trigger validasi
    _updateController();
  }

  Widget _buildDisplay() {
    final displayValue = _display;
    final operatorDisplay = _operator != null ? ' $_operator' : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_firstOperand != null && _operator != null)
            Text(
              '${_formatCurrency.format(_firstOperand!)}$operatorDisplay',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          Text(
            displayValue,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    String text, {
    Color? color,
    Color? textColor,
    VoidCallback? onPressed,
    double fontSize = 20,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: color ?? Colors.white,
              foregroundColor: textColor ?? Colors.black87,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              widget.labelText!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        _buildDisplay(),
        const SizedBox(height: 8),
        // Row 1: C, ⌫, x, ÷ → pakai x dan -
        Row(
          children: [
            _buildButton('C',
                color: Colors.red.shade50,
                textColor: Colors.red,
                onPressed: _onClear),
            _buildButton('⌫',
                color: Colors.orange.shade50,
                textColor: Colors.orange,
                onPressed: _onBackspace),
            _buildButton('x',
                color: Colors.blue.shade50,
                textColor: Colors.blue,
                onPressed: () => _onOperatorPress('x')),
            _buildButton('-',
                color: Colors.blue.shade50,
                textColor: Colors.blue,
                onPressed: () => _onOperatorPress('-')),
          ],
        ),
        const SizedBox(height: 4),
        // Row 2: 7, 8, 9, +
        Row(
          children: [
            _buildButton('7', onPressed: () => _onDigitPress('7')),
            _buildButton('8', onPressed: () => _onDigitPress('8')),
            _buildButton('9', onPressed: () => _onDigitPress('9')),
            _buildButton('+',
                color: Colors.blue.shade50,
                textColor: Colors.blue,
                onPressed: () => _onOperatorPress('+')),
          ],
        ),
        const SizedBox(height: 4),
        // Row 3: 4, 5, 6, =
        Row(
          children: [
            _buildButton('4', onPressed: () => _onDigitPress('4')),
            _buildButton('5', onPressed: () => _onDigitPress('5')),
            _buildButton('6', onPressed: () => _onDigitPress('6')),
            _buildButton('=',
                color: Colors.green.shade50,
                textColor: Colors.green,
                onPressed: _onEqualsPress),
          ],
        ),
        const SizedBox(height: 4),
        // Row 4: 1, 2, 3, OK
        Row(
          children: [
            _buildButton('1', onPressed: () => _onDigitPress('1')),
            _buildButton('2', onPressed: () => _onDigitPress('2')),
            _buildButton('3', onPressed: () => _onDigitPress('3')),
            _buildButton('✓',
                color: Colors.green,
                textColor: Colors.white,
                fontSize: 22,
                onPressed: _onOk),
          ],
        ),
        const SizedBox(height: 4),
        // Row 5: 00, 0, .
        Row(
          children: [
            _buildButton('00', onPressed: () => _onDigitPress('00')),
            _buildButton('0', onPressed: () => _onDigitPress('0')),
            _buildButton('.', onPressed: _onDotPress),
            const Expanded(child: SizedBox()), // Spacer
          ],
        ),
        // Validator error text
        if (widget.validator != null)
          Builder(
            builder: (context) {
              final error = widget.validator!(widget.controller.text);
              if (error != null) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8, left: 12),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
      ],
    );
  }
}
