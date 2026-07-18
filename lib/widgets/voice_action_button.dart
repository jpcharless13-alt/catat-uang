// lib/widgets/voice_action_button.dart

import 'package:flutter/material.dart';

class VoiceActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color activeColor;
  final bool isListening;
  final VoidCallback onPressed;

  const VoiceActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.activeColor,
    required this.isListening,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FloatingActionButton(
          heroTag: null, // Set to null to allow multiple FABs on one screen
          onPressed: onPressed,
          backgroundColor: isListening ? activeColor : backgroundColor,
          tooltip: label,
          child: Icon(icon, size: 30),
        ),
        const SizedBox(height: 4),
        Text(label),
      ],
    );
  }
}
