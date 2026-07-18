// lib/screens/onboarding/account_onboarding_sheet.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/account_model.dart';

class AccountOnboardingSheet extends StatefulWidget {
  const AccountOnboardingSheet({super.key});

  @override
  State<AccountOnboardingSheet> createState() => _AccountOnboardingSheetState();
}

class _AccountOnboardingSheetState extends State<AccountOnboardingSheet> {
  final Map<String, bool> _suggestedAccounts = {
    'Cash': true,
    'BCA': true,
    'GoPay': true,
    'ShopeePay': false,
    'Mandiri': false,
    'OVO': false,
  };

  final Map<String, String> _accountTypes = {
    'Cash': 'Cash',
    'BCA': 'Bank',
    'GoPay': 'E-Wallet',
    'ShopeePay': 'E-Wallet',
    'Mandiri': 'Bank',
    'OVO': 'E-Wallet',
  };

  final _customAccountController = TextEditingController();

  void _saveAndContinue() async {
    final accountBox = Hive.box<Account>('accounts');
    final settingsBox = Hive.box('settings');
    bool isFirstAccount = true;

    for (var entry in _suggestedAccounts.entries) {
      if (entry.value) {
        final newAccount = Account(
          id: const Uuid().v4(),
          userId: 'default_user',
          namaAkun: entry.key,
          tipeAkun: _accountTypes[entry.key] ?? 'Bank',
          saldoAwal: 0.0,
          saldoSaatIni: 0.0,
          createdAt: DateTime.now(),
        );
        await accountBox.put(newAccount.id, newAccount);
        if (isFirstAccount) {
          await settingsBox.put('defaultAccountId', newAccount.id);
          await settingsBox.put('defaultIncomeAccountId', newAccount.id);
          isFirstAccount = false;
        }
      }
    }

    if (_customAccountController.text.trim().isNotEmpty) {
      final newAccount = Account(
        id: const Uuid().v4(),
        userId: 'default_user',
        namaAkun: _customAccountController.text.trim(),
        tipeAkun: 'Bank',
        saldoAwal: 0.0,
        saldoSaatIni: 0.0,
        createdAt: DateTime.now(),
      );
      await accountBox.put(newAccount.id, newAccount);
      if (isFirstAccount) {
        await settingsBox.put('defaultAccountId', newAccount.id);
        await settingsBox.put('defaultIncomeAccountId', newAccount.id);
        isFirstAccount = false;
      }
    }

    await settingsBox.put('hasCompletedAccountOnboarding', true);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Langkah Terakhir!',
                style: Theme.of(context).textTheme.headlineMedium),
            const Text(
                'Pilih akun keuangan yang Anda miliki. Ini bisa berupa dompet, bank, atau e-wallet.'),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: _suggestedAccounts.keys.map((accountName) {
                return FilterChip(
                  label: Text(accountName),
                  selected: _suggestedAccounts[accountName]!,
                  onSelected: (bool selected) {
                    setState(() {
                      _suggestedAccounts[accountName] = selected;
                    });
                  },
                );
              }).toList(),
            ),
            const Divider(height: 30),
            TextField(
              controller: _customAccountController,
              decoration: const InputDecoration(
                labelText: 'Tambah akun sendiri (opsional)',
                hintText: 'Contoh: Tabungan BRI',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveAndContinue,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Selesai & Mulai Mencatat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
