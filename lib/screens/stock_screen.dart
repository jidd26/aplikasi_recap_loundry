import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/stock_item_card.dart';
import '../widgets/section_header.dart';
import '../services/laundry_state.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final _state = LaundryState();

  void _showAddStockDialog() {
    final formKey = GlobalKey<FormState>();
    String name = '';
    double currentQty = 0;
    double maxQty = 0;
    String unit = 'Pcs';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          title: Text('Tambah Barang Persediaan', style: AppTheme.headlineMedium),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(
                        labelText: 'Nama Barang',
                        hintText: 'Contoh: Gas LPG, Detergen'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama barang wajib diisi'
                        : null,
                    onSaved: (value) => name = value?.trim() ?? '',
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  TextFormField(
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Kapasitas Maksimal',
                        hintText: 'Contoh: 20'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Wajib diisi';
                      if (double.tryParse(value) == null) return 'Harus angka';
                      return null;
                    },
                    onSaved: (value) => maxQty = double.tryParse(value ?? '0') ?? 0,
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  TextFormField(
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Sisa Saat Ini', hintText: 'Contoh: 5'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Wajib diisi';
                      if (double.tryParse(value) == null) return 'Harus angka';
                      return null;
                    },
                    onSaved: (value) => currentQty = double.tryParse(value ?? '0') ?? 0,
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  TextFormField(
                    decoration: const InputDecoration(
                        labelText: 'Satuan',
                        hintText: 'Contoh: Tabung, Liter, Kg'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Satuan wajib diisi'
                        : null,
                    onSaved: (value) => unit = value?.trim() ?? 'Pcs',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  formKey.currentState?.save();
                  if (currentQty <= maxQty) {
                    _state.addStockItem(
                        name: name, quantity: currentQty, unit: unit, maxQuantity: maxQty);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Stok $name berhasil ditambahkan!'),
                        backgroundColor: AppColors.statusCashIn));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: const Text('Sisa saat ini tidak boleh melebihi kapasitas maksimal!'),
                        backgroundColor: AppColors.statusCashOut));
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _showRestockQtyDialog(StockItem item) {
    final controller = TextEditingController(text: item.quantity.toString());
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          title: Text('Rekap Sisa ${item.name}', style: AppTheme.headlineMedium),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ketik sisa ${item.name} saat ini pas rekap tutup shift.', style: AppTheme.bodySmall),
                const SizedBox(height: AppTheme.spacingS),
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Sisa Sekarang (${item.unit})'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(controller.text);
                if (val != null && val >= 0 && val <= item.maxQuantity) {
                  _state.updateStock(item.id, val);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Sisa ${item.name} berhasil direkap!'),
                      backgroundColor: AppColors.statusCashIn));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Nilai tidak valid! (Max: ${item.maxQuantity})'),
                      backgroundColor: AppColors.statusCashOut));
                }
              },
              child: const Text('Simpan Rekap'),
            ),
          ],
        );
      },
    );
  }

  void _showEditStockDetailDialog(StockItem item) {
    final formKey = GlobalKey<FormState>();
    String name = item.name;
    double maxQty = item.maxQuantity;
    String unit = item.unit;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          title: Text('Edit Data ${item.name}', style: AppTheme.headlineMedium),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: name,
                    decoration: const InputDecoration(labelText: 'Nama Barang Gudang'),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Wajib diisi' : null,
                    onSaved: (value) => name = value?.trim() ?? '',
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  TextFormField(
                    initialValue: maxQty.toString(),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Kapasitas Maksimal Gudang'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Wajib diisi';
                      if (double.tryParse(value) == null) return 'Harus angka';
                      return null;
                    },
                    onSaved: (value) => maxQty = double.tryParse(value ?? '0') ?? 0,
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  TextFormField(
                    initialValue: unit,
                    decoration: const InputDecoration(labelText: 'Satuan Ukuran'),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Wajib diisi' : null,
                    onSaved: (value) => unit = value?.trim() ?? 'Liter',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  formKey.currentState?.save();
                  _state.editStockDetail(id: item.id, name: name, unit: unit, maxQuantity: maxQty);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Data ${item.name} berhasil diubah!'),
                      backgroundColor: AppColors.statusCashIn));
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteStockDialog(StockItem item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          title: Text('Hapus ${item.name}?', style: AppTheme.headlineMedium.copyWith(color: Colors.red)),
          content: Text('Menghapus barang ini dari daftar stok gudang.', style: AppTheme.bodySmall),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusCashOut, foregroundColor: Colors.white),
              onPressed: () {
                _state.removeStockItem(item.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('${item.name} berhasil dihapus.'),
                    backgroundColor: AppColors.statusCashOut));
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _state,
          builder: (context, child) {
            final criticalItems = _state.stockItems.where((s) => s.level < 0.2).toList();
                
            return ListView(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.marginMobile),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(AppTheme.radiusXL),
                        bottomRight: Radius.circular(AppTheme.radiusXL)),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Stok Barang', style: AppTheme.headlineLargeMobile),
                          const SizedBox(height: 4),
                          Text('Rekap persediaan akhir shift.',
                              style: AppTheme.bodySmall.copyWith(color: AppColors.onSurfaceVariant)),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: _showAddStockDialog,
                        icon: const Icon(Icons.add, size: 16 ,color: Colors.white,),
                        label: const Text('Barang Baru'),
                        style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spacingM),

                // Critical alert gudang
                if (criticalItems.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.marginMobile),
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      decoration: BoxDecoration(
                          color: AppColors.statusCashOut.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                          border: Border.all(color: AppColors.statusCashOut.withValues(alpha: 0.2))),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppColors.statusCashOut, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Stok Barang Kritis!',
                                    style: AppTheme.bodySmall.copyWith(
                                        fontWeight: FontWeight.w700, color: AppColors.statusCashOut)),
                                const SizedBox(height: 4),
                                Text('Sisa (${criticalItems.map((e) => e.name).join(', ')}) sangat rendah.',
                                    style: AppTheme.labelCaps.copyWith(
                                        color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w400)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: AppTheme.spacingL),

                // STOK GUDANG PURE
                const SectionHeader(title: 'Daftar Barang (Ketuk untuk rekap sisa)'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.marginMobile),
                  child: _state.stockItems.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                              border: Border.all(color: const Color(0xFFE5E5EA))),
                          child: Column(
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.outlineVariant),
                              const SizedBox(height: 12),
                              Text('Belum Ada Stok Barang',
                                  style: AppTheme.headlineMedium.copyWith(color: AppColors.outline)),
                              const SizedBox(height: 8),
                              Text('Tambahkan barang (Detergen, Plastik, Gas LPG, dll) lewat tombol Barang Baru.',
                                  style: AppTheme.bodySmall.copyWith(color: AppColors.onSurfaceVariant),
                                  textAlign: TextAlign.center),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            for (final stock in _state.stockItems) ...[
                              StockItemCard(
                                name: stock.name,
                                stock: '${stock.quantity}',
                                unit: stock.unit,
                                level: stock.level,
                                icon: stock.icon,
                                onTap: () => _showRestockQtyDialog(stock),
                                onEdit: () => _showEditStockDetailDialog(stock),
                                onDelete: () => _showDeleteStockDialog(stock),
                              ),
                              const SizedBox(height: AppTheme.spacingS),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: AppTheme.spacingXXL),
              ],
            );
          },
        ),
      ),
    );
  }
}