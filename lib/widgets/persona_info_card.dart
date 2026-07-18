// lib/widgets/persona_info_card.dart

import 'package:flutter/material.dart';
import 'package:catat_uang/screens/persona_selector_screen.dart';

class PersonaInfoCard extends StatelessWidget {
  final String personaName;

  const PersonaInfoCard({
    super.key,
    required this.personaName,
  });

  String _getEmoji(String name) {
    switch (name.toLowerCase()) {
      case 'genz':
      case 'gen z':
        return '👾';
      case 'ayah':
        return '👨';
      case 'ibu':
        return '👩';
      default:
        return '💡';
    }
  }

  Color _getColor(String name) {
    switch (name.toLowerCase()) {
      case 'genz':
      case 'gen z':
        return Colors.purple;
      case 'ayah':
        return Colors.blue;
      case 'ibu':
        return Colors.pink;
      default:
        return Colors.deepPurple;
    }
  }

  String _getLabel(String name) {
    switch (name.toLowerCase()) {
      case 'genz':
      case 'gen z':
        return 'Gen Z';
      case 'ayah':
        return 'Ayah';
      case 'ibu':
        return 'Ibu';
      default:
        return name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor(personaName);
    final emoji = _getEmoji(personaName);
    final label = _getLabel(personaName);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const PersonaSelectorScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.08),
                color.withOpacity(0.03),
              ],
            ),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Persona: $label',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ketuk untuk mengubah persona',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
