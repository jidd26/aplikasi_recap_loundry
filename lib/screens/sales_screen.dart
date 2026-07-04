import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../widgets/section_header.dart';
import '../widgets/service_chip.dart';
import '../services/laundry_state.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  String _selectedCategory = 'Semua';
  final Map<String, int> _cart = {};
  final _state = LaundryState();
  final _formatter =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  void _showAddProductDialog() {
    final formKey = GlobalKey<FormState>();
    String name = '';
    double price = 0;
    String category = 'Sabun';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surfaceCard,
              title: Text('Tambah Produk Jualan Baru',
                  style: AppTheme.headlineMedium),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Nama Produk',
                          hintText: 'Contoh: Sabun Wangi, Teh Manis',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Nama produk wajib diisi'
                                : null,
                        onSaved: (value) => name = value?.trim() ?? '',
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      TextFormField(
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Harga Jual (Rp)',
                          hintText: 'Contoh: 5000',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty)
                            return 'Harga wajib diisi';
                          if (double.tryParse(value) == null)
                            return 'Harga harus angka';
                          return null;
                        },
                        onSaved: (value) =>
                            price = double.tryParse(value ?? '0') ?? 0,
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      DropdownButtonFormField<String>(
                        value: category,
                        decoration:
                            const InputDecoration(labelText: 'Kategori'),
                        // 🛠️ Opsi 'Snack' sudah dihapus dari dropdown input
                        items: ['Sabun', 'Minuman']
                            .map((cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => category = val);
                          }
                        },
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
                      _state.addProductItem(
                          name: name, price: price, category: category);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Produk $name berhasil ditambahkan!'),
                          backgroundColor: AppColors.statusCashIn,
                        ),
                      );
                    }
                  },
                  child: const Text('Tambah'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  int get _totalItems => _cart.values.fold(0, (a, b) => a + b);

  double get _totalPrice {
    double total = 0;
    _cart.forEach((productId, qty) {
      final product = _state.products.firstWhere((p) => p.id == productId);
      total += product.price * qty;
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _state,
          builder: (context, child) {
            // Filter products dynamically
            final filteredProducts = _selectedCategory == 'Semua'
                ? _state.products
                : _state.products
                    .where((p) => p.category == _selectedCategory)
                    .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(AppTheme.marginMobile),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(AppTheme.radiusXL),
                      bottomRight: Radius.circular(AppTheme.radiusXL),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Menu/Penjualan',
                                    style: AppTheme.headlineLargeMobile),
                                const SizedBox(height: 4),
                                Text('Kelola transaksi tambahan toko.',
                                    style: AppTheme.bodySmall.copyWith(
                                        color: AppColors.onSurfaceVariant)),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _showAddProductDialog,
                            icon: const Icon(Icons.add, size: 16 ,color: Colors.white,),
                            label: const Text('Produk Baru'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacingM),

                // Category chips
                if (_state.products.isNotEmpty)
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.marginMobile),
                      children: [
                        // 🛠️ Kategori 'Snack' sudah dihapus dari filter list tab atas
                        for (final cat in [
                          'Semua',
                          'Sabun',
                          'Minuman'
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ServiceChip(
                              label: cat,
                              isSelected: _selectedCategory == cat,
                              onTap: () =>
                                  setState(() => _selectedCategory = cat),
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppTheme.spacingS),

                const SectionHeader(title: 'Produk Jualan'),

                // Product Grid or Empty State
                Expanded(
                  child: _state.products.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.shopping_basket_outlined,
                                    size: 64, color: AppColors.outlineVariant),
                                const SizedBox(height: 16),
                                Text(
                                  'Belum Ada Produk Jualan',
                                  style: AppTheme.headlineMedium
                                      .copyWith(color: AppColors.outline),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  // 🛠️ Narasi teks bantuan disesuaikan tanpa kata snack
                                  'Klik tombol "Produk Baru" di atas untuk menambahkan produk yang bisa dijual (sabun, minuman, dll).',
                                  style: AppTheme.bodySmall.copyWith(
                                      color: AppColors.onSurfaceVariant),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.marginMobile,
                              vertical: AppTheme.spacingS),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.82,
                            crossAxisSpacing: AppTheme.spacingS,
                            mainAxisSpacing: AppTheme.spacingS,
                          ),
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, i) {
                            final p = filteredProducts[i];
                            final qty = _cart[p.id] ?? 0;
                            return _ProductTile(
                              name: p.name,
                              price: _formatter.format(p.price),
                              icon: p.icon,
                              qty: qty,
                              onAdd: () =>
                                  setState(() => _cart[p.id] = qty + 1),
                              onRemove: () => setState(() {
                                if (qty <= 1) {
                                  _cart.remove(p.id);
                                } else {
                                  _cart[p.id] = qty - 1;
                                }
                              }),
                            );
                          },
                        ),
                ),

                // Cart bar
                if (_totalItems > 0)
                  Container(
                    padding: const EdgeInsets.all(AppTheme.marginMobile),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceCard,
                      border: Border(top: BorderSide(color: Color(0xFFE5E5EA))),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusDefault),
                          ),
                          child: const Icon(Icons.shopping_basket,
                              color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('$_totalItems item dipilih',
                                  style: AppTheme.bodySmall
                                      .copyWith(fontWeight: FontWeight.w600)),
                              Text(_formatter.format(_totalPrice),
                                  style: AppTheme.labelCaps.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            final detailsList = <String>[];
                            _cart.forEach((id, qty) {
                              final prod =
                                  _state.products.firstWhere((p) => p.id == id);
                              detailsList.add('${prod.name} (x$qty)');
                            });

                            _state.addTransaction(
                              title: 'Penjualan Tambahan',
                              subtitle: detailsList.join(', '),
                              amount: _totalPrice,
                              isIncome: true,
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Transaksi penjualan ${_formatter.format(_totalPrice)} berhasil!'),
                                backgroundColor: AppColors.statusCashIn,
                              ),
                            );

                            setState(() {
                              _cart.clear();
                            });
                          },
                          child: const Text('Checkout'),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final String name, price;
  final IconData icon;
  final int qty;
  final VoidCallback onAdd, onRemove;

  const _ProductTile({
    required this.name,
    required this.price,
    required this.icon,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primaryFixed.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
            ),
            child: Icon(icon, size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(name,
              style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(price,
              style: AppTheme.dataMono.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w700)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (qty > 0) ...[
                _Btn(Icons.remove, false, onRemove),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('$qty',
                      style: AppTheme.bodySmall
                          .copyWith(fontWeight: FontWeight.w700)),
                ),
              ],
              _Btn(Icons.add, true, onAdd),
            ],
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;
  const _Btn(this.icon, this.primary, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: primary ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
        ),
        child: Icon(icon,
            size: 16,
            color: primary ? AppColors.onPrimary : AppColors.onSurfaceVariant),
      ),
    );
  }
}