// lib/screens/add_goal_record_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../models/goal_record_model.dart';
import '../services/api_service.dart';

/// Form tambah setoran ke tujuan finansial.
class AddGoalRecordScreen extends StatefulWidget {
  final String goalId;

  const AddGoalRecordScreen({super.key, required this.goalId});

  @override
  State<AddGoalRecordScreen> createState() => _AddGoalRecordScreenState();
}

class _AddGoalRecordScreenState extends State<AddGoalRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nominalController = TextEditingController();
  final _catatanController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nominalController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final data = {
      'nominal': double.tryParse(_nominalController.text) ?? 0,
      'catatan': _catatanController.text.trim().isNotEmpty
          ? _catatanController.text.trim()
          : null,
    };

    final response = await ApiService.createGoalRecord(widget.goalId, data);

    setState(() => _isSaving = false);

    if (response['success'] == true) {
      final recordData = response['data']['data'] ?? response['data'];
      final record = GoalRecord.fromJson(
          recordData is Map<String, dynamic> ? recordData : {
            ...data,
            'id': const Uuid().v4(),
            'goal_id': widget.goalId,
            'created_at': DateTime.now().toIso8601String(),
          });
      if (mounted) Navigator.of(context).pop(record);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${response['error'] ?? 'Unknown error'}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Setoran'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(icon: const Icon(Icons.save), onPressed: _save),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Setor Dana ke Tujuan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nominalController,
                decoration: const InputDecoration(
                  labelText: 'Nominal Setoran',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.savings),
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: true,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final n = double.tryParse(v);
                  if (n == null || n <= 0) return 'Nominal tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _catatanController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                  hintText: 'Misal: "Bonus bulan ini"',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.savings),
                  label: const Text('Setor Dana'),
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
