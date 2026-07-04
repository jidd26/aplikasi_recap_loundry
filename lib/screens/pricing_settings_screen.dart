import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/laundry_state.dart';

/// Layar konfigurasi harga laundry per kategori.
/// Kasir bisa mengubah harga kapan saja (tersimpan di Hive).
class PricingSettingsScreen extends StatefulWidget {
  const PricingSettingsScreen({super.key});

  @override
  State<PricingSettingsScreen> createState() => _PricingSettingsScreenState();
}

class _PricingSettingsScreenState extends State<PricingSettingsScreen> {
  final _state = LaundryState();
  final _formKey = GlobalKey<FormState>();

  late Map<String, TextEditingController> _controllers;

  static const _labels = {
    'ditempat_cuci': 'Ditempat — Cuci (Rp/kg)',
    'ditempat_kering': 'Ditempat — Kering (Rp/kg)',
    'ditempat_setrika': 'Ditempat — Setrika (Rp/kg)',
    'dropout_cuci': 'Drop Out — Cuci (Rp/kg)',
    'dropout_kering': 'Drop Out — Kering (Rp/kg)',
    'dropout_setrika': 'Drop Out — Setrika (Rp/kg)',
  };

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final key in _labels.keys)
        key: TextEditingController(
          text: _state.pricing.prices[key]?.toInt().toString() ?? '0',
        )
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final newPrices = <String, double>{};
    _controllers.forEach((key, ctrl) {
      newPrices[key] = double.tryParse(ctrl.text) ?? 0;
    });
    await _state.savePricing(newPrices);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga berhasil disimpan!'),
          backgroundColor: AppColors.statusCashIn,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        title: const Text('Pengaturan Harga Laundry'),
        actions: [
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Simpan'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.marginMobile),
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                color: AppColors.primaryFixed.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Harga dihitung per kg. Kasir juga bisa override manual saat input order.',
                      style: AppTheme.bodySmall.copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Ditempat section
            Text('DITEMPAT', style: AppTheme.labelCaps.copyWith(color: AppColors.serviceStandard)),
            const SizedBox(height: AppTheme.spacingS),
            for (final key in ['ditempat_cuci', 'ditempat_kering', 'ditempat_setrika'])
              Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                child: TextFormField(
                  controller: _controllers[key],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _labels[key],
                    prefixText: 'Rp ',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Wajib diisi';
                    if (double.tryParse(v) == null) return 'Harus angka';
                    return null;
                  },
                ),
              ),

            const SizedBox(height: AppTheme.spacingM),

            // Drop Out section
            Text('DROP OUT (EKSPRES)', style: AppTheme.labelCaps.copyWith(color: AppColors.serviceDropout)),
            const SizedBox(height: AppTheme.spacingS),
            for (final key in ['dropout_cuci', 'dropout_kering', 'dropout_setrika'])
              Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                child: TextFormField(
                  controller: _controllers[key],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _labels[key],
                    prefixText: 'Rp ',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Wajib diisi';
                    if (double.tryParse(v) == null) return 'Harus angka';
                    return null;
                  },
                ),
              ),

            const SizedBox(height: AppTheme.spacingL),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Simpan Harga'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
