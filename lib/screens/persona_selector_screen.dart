// lib/screens/persona_selector_screen.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/persona_model.dart';
import '../services/persona_service.dart';

/// Screen untuk memilih persona: Gen Z 👾, Ayah 👨, Ibu 👩
class PersonaSelectorScreen extends StatefulWidget {
  final bool isFromOnboarding;

  const PersonaSelectorScreen({
    super.key,
    this.isFromOnboarding = false,
  });

  @override
  State<PersonaSelectorScreen> createState() => _PersonaSelectorScreenState();
}

class _PersonaSelectorScreenState extends State<PersonaSelectorScreen> {
  String? _selectedPersona;
  bool _loading = false;
  bool _saving = false;

  final List<Map<String, dynamic>> _personas = [
    {
      'id': 'genz',
      'name': 'Gen Z',
      'emoji': '👾',
      'description': 'Mahasiswa atau fresh graduate, mulai belajar atur uang.',
      'color': Colors.purple,
      'icon': Icons.school,
      'iconPath': 'assets/coffee/icons/persona/persona-genz.png',
      'sampleInsight':
          'Minggu ini 42% uangmu habis untuk nongkrong. Itu Rp 350rb. Kalau kurangin 2x seminggu, kamu bisa hemat Rp 180rb sebulan. Kopi rumah gak seburuk itu kok ☕',
      'sampleNotif':
          'Budget Nongkrong & Kafe sudah over! Mungkin bisa tahan dulu. Kopi instan di rumah gak seburuk itu ☕',
    },
    {
      'id': 'ayah',
      'name': 'Ayah',
      'emoji': '👨',
      'description': 'Kepala keluarga, fokus investasi & proteksi.',
      'color': Colors.blue,
      'icon': Icons.family_restroom,
      'iconPath': 'assets/coffee/icons/persona/persona-ayah.png',
      'sampleInsight':
          'Rasio pengeluaran terhadap pemasukan bulan ini 78%, masih di batas aman. Tagihan asuransi jiwa jatuh tempo 5 hari lagi. Pastikan dana tersedia.',
      'sampleNotif':
          'Anggaran Nongkrong & Kafe telah melebihi batas. Evaluasi pengeluaran non-esensial diperlukan.',
    },
    {
      'id': 'ibu',
      'name': 'Ibu',
      'emoji': '👩',
      'description': 'Atur belanja harian, tagihan, & kebutuhan keluarga.',
      'color': Colors.pink,
      'icon': Icons.home,
      'iconPath': 'assets/coffee/icons/persona/persona-ibu.png',
      'sampleInsight':
          'Bunda, anggaran belanja dapur sudah terpakai 65% di minggu kedua. Stok beras masih ada untuk 5 hari. Mungkin bisa manfaatkan bahan yang ada untuk 3 hari ke depan 🍚',
      'sampleNotif':
          'Bunda, anggaran Nongkrong & Kafe sudah melebihi batas. Yuk, cari alternatif yang lebih hemat. 💪',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentPersona();
  }

  Future<void> _loadCurrentPersona() async {
    setState(() => _loading = true);
    try {
      final persona = await PersonaService.getPersona();
      if (mounted) {
        setState(() {
          _selectedPersona = persona.personaType;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _savePersona() async {
    if (_selectedPersona == null) return;

    setState(() => _saving = true);
    final result = await PersonaService.updatePersona(_selectedPersona!);
    setState(() => _saving = false);

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Persona berhasil disimpan! ${result.emoji} ${result.displayName}',
          ),
          backgroundColor: Colors.green,
        ),
      );

      if (widget.isFromOnboarding) {
        Navigator.of(context).pop(_selectedPersona);
      } else {
        Navigator.of(context).pop(true);
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan persona. Coba lagi.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Persona'),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Siapa kamu?',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pilih persona yang paling cocok. Insight dan notifikasi akan disesuaikan dengan gaya hidupmu.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Persona cards
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _personas.length,
                    itemBuilder: (context, index) {
                      final persona = _personas[index];
                      final isSelected = _selectedPersona == persona['id'];
                      final color = persona['color'] as Color;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPersona = persona['id'];
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withOpacity(0.08)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? color
                                  : Colors.grey.shade300,
                              width: isSelected ? 2.5 : 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: color.withOpacity(0.2),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Column(
                            children: [
                              // Header persona
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Row(
                                  children: [
                                    // Coffee icon
                                    Image.asset(
                                      persona['iconPath'] as String? ?? 'assets/coffee/icons/persona/persona-genz.png',
                                      width: 48,
                                      height: 48,
                                      errorBuilder: (context, error, stackTrace) => Text(
                                        persona['emoji'] as String,
                                        style: const TextStyle(fontSize: 40),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            persona['name'] as String,
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: isSelected
                                                  ? color
                                                  : Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            persona['description'] as String,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      Icon(
                                        Icons.check_circle,
                                        color: color,
                                        size: 28,
                                      ),
                                  ],
                                ),
                              ),

                              // Contoh insight & notifikasi (hanya jika selected)
                              if (isSelected) ...[
                                Divider(
                                  height: 1,
                                  color: Colors.grey.shade200,
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Contoh insight
                                      _buildExampleSection(
                                        icon: Icons.lightbulb_outline,
                                        label: 'Contoh Insight Harian',
                                        text: persona['sampleInsight']
                                            as String,
                                        color: color,
                                      ),
                                      const SizedBox(height: 12),
                                      // Contoh notifikasi
                                      _buildExampleSection(
                                        icon: Icons.notifications_outlined,
                                        label: 'Contoh Notifikasi',
                                        text: persona['sampleNotif']
                                            as String,
                                        color: color,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom action
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _selectedPersona != null && !_saving
                            ? _savePersona
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2596BE),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _selectedPersona != null
                                    ? 'Pilih ${_personas.firstWhere((p) => p['id'] == _selectedPersona)['name']}'
                                    : 'Pilih Persona',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildExampleSection({
    required IconData icon,
    required String label,
    required String text,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
