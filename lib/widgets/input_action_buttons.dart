// lib/widgets/input_action_buttons.dart

import 'package:flutter/material.dart';

class InputActionButtons extends StatelessWidget {
  final bool isListening;
  final String activeMode;
  final Function(String) onToggleListening;

  const InputActionButtons({
    super.key,
    required this.isListening,
    required this.activeMode,
    required this.onToggleListening,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Tombol Catat
          Column(
            children: [
              FloatingActionButton(
                heroTag: 'fab_catat',
                onPressed: () => onToggleListening('catat'),
                backgroundColor: isListening && activeMode == 'catat'
                    ? Colors.red
                    : Colors.blue,
                tooltip: 'Catat Transaksi',
                child: const Icon(Icons.mic, size: 30),
              ),
              const SizedBox(height: 4),
              const Text("Catat")
            ],
          ),
          // Tombol Tanya/Wawasan
          Column(
            children: [
              FloatingActionButton(
                heroTag: 'fab_tanya',
                onPressed: () => onToggleListening('wawasan'),
                backgroundColor: isListening && activeMode == 'wawasan'
                    ? Colors.red
                    : Colors.teal,
                tooltip: 'Tanya AI',
                child: const Icon(Icons.lightbulb_outline, size: 30),
              ),
              const SizedBox(height: 4),
              const Text("Tanya")
            ],
          ),
        ],
      ),
    );
  }
}
