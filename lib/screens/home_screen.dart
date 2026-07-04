import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../widgets/summary_card.dart';
import '../widgets/section_header.dart';
import '../services/laundry_state.dart';
import '../services/export_service.dart';
import 'pricing_settings_screen.dart';
import '../services/sound_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _state = LaundryState();
  final _fmt =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  void _showExport() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXL)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.marginMobile),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Export Rekap', style: AppTheme.headlineMedium),
                const SizedBox(height: AppTheme.spacingM),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf,
                      color: AppColors.statusCashOut),
                  title: const Text('Export ke PDF'),
                  onTap: () {
                    Navigator.pop(context);
                    ExportService.exportToPdf(
                        _state.orders, _state.transactions, _state.stockItems);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.table_chart, color: Colors.green),
                  title: const Text('Export ke Excel (CSV)'),
                  onTap: () {
                    Navigator.pop(context);
                    ExportService.exportToCsv(
                        _state.orders, _state.transactions, _state.stockItems);
                  },
                ),
              ]),
        ),
      ),
    );
  }

  void _showAddOrder() {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final weightCtrl = TextEditingController();
    bool isDropout = false;
    bool hasCuci = true, hasKering = false, hasSetrika = false;
    // Manual price overrides per service (null = use config)
    final Map<String, TextEditingController> priceCtrl = {
      'cuci': TextEditingController(),
      'kering': TextEditingController(),
      'setrika': TextEditingController(),
    };
    final Map<String, int> cart = {};

    void refreshPriceHints(String category, double weight, StateSetter set) {
      if (hasCuci && priceCtrl['cuci']!.text.isEmpty) {
        final p = _state.pricing.getPrice(category, 'cuci') * weight;
        priceCtrl['cuci']!.text = p > 0 ? p.toInt().toString() : '';
      }
      if (hasKering && priceCtrl['kering']!.text.isEmpty) {
        final p = _state.pricing.getPrice(category, 'kering') * weight;
        priceCtrl['kering']!.text = p > 0 ? p.toInt().toString() : '';
      }
      if (hasSetrika && priceCtrl['setrika']!.text.isEmpty) {
        final p = _state.pricing.getPrice(category, 'setrika') * weight;
        priceCtrl['setrika']!.text = p > 0 ? p.toInt().toString() : '';
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXL)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final category = isDropout ? 'dropout' : 'ditempat';
          final w = double.tryParse(weightCtrl.text) ?? 0.0;

          double laundryTotal = 0;
          if (hasCuci)
            laundryTotal += double.tryParse(priceCtrl['cuci']!.text) ??
                _state.pricing.getPrice(category, 'cuci') * w;
          if (hasKering)
            laundryTotal += double.tryParse(priceCtrl['kering']!.text) ??
                _state.pricing.getPrice(category, 'kering') * w;
          if (hasSetrika)
            laundryTotal += double.tryParse(priceCtrl['setrika']!.text) ??
                _state.pricing.getPrice(category, 'setrika') * w;

          double shopTotal = 0;
          cart.forEach((id, qty) {
            final p = _state.products.firstWhere((p) => p.id == id);
            shopTotal += p.price * qty;
          });
          final grand = laundryTotal + shopTotal;

          return Padding(
            padding: EdgeInsets.fromLTRB(
                16, 12, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                          child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                  color: AppColors.outlineVariant,
                                  borderRadius: BorderRadius.circular(2)))),
                      const SizedBox(height: 12),
                      Text('Order Baru',
                          style: AppTheme.headlineMedium),
                      const SizedBox(height: AppTheme.spacingM),

                      // Customer name
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Nama Customer',
                            hintText: 'Masukkan nama pelanggan'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      // Category
                      Text('KATEGORI', style: AppTheme.labelCaps),
                      const SizedBox(height: 6),
                      Row(children: [
                        Expanded(
                            child: ChoiceChip(
                          label: const Text('Ditempat'),
                          selected: !isDropout,
                          onSelected: (_) {
                            set(() {
                              isDropout = false;
                              priceCtrl.forEach((_, c) => c.clear());
                            });
                          },
                        )),
                        const SizedBox(width: 8),
                        Expanded(
                            child: ChoiceChip(
                          label: const Text('Drop Out'),
                          selected: isDropout,
                          onSelected: (_) {
                            set(() {
                              isDropout = true;
                              priceCtrl.forEach((_, c) => c.clear());
                            });
                          },
                        )),
                      ]),
                      const SizedBox(height: AppTheme.spacingM),

                      // Weight
                      TextFormField(
                        controller: weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                            labelText: 'Berat Laundry (kg)', hintText: '3.5'),
                        onChanged: (v) {
                          priceCtrl.forEach((_, c) => c.clear());
                          set(() {});
                        },
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Wajib diisi';
                          if (double.tryParse(v) == null) return 'Harus angka';
                          return null;
                        },
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      // Services + manual price
                      Text('JASA (centang + harga bisa diubah)',
                          style: AppTheme.labelCaps),
                      const SizedBox(height: 6),
                      _ServiceRow(
                        'Cuci',
                        hasCuci,
                        priceCtrl['cuci']!,
                        (val) {
                          set(() {
                            hasCuci = val;
                            if (!val) {
                              priceCtrl['cuci']!.clear();
                            } else {
                              refreshPriceHints(category, w, set);
                            }
                          });
                        },
                        isDropout
                            ? AppColors.serviceDropout
                            : AppColors.serviceStandard,
                      ),
                      _ServiceRow(
                        'Kering',
                        hasKering,
                        priceCtrl['kering']!,
                        (val) {
                          set(() {
                            hasKering = val;
                            if (!val) {
                              priceCtrl['kering']!.clear();
                            } else {
                              refreshPriceHints(category, w, set);
                            }
                          });
                        },
                        isDropout
                            ? AppColors.serviceDropout
                            : AppColors.serviceStandard,
                      ),
                      _ServiceRow(
                        'Setrika',
                        hasSetrika,
                        priceCtrl['setrika']!,
                        (val) {
                          set(() {
                            hasSetrika = val;
                            if (!val) {
                              priceCtrl['setrika']!.clear();
                            } else {
                              refreshPriceHints(category, w, set);
                            }
                          });
                        },
                        isDropout
                            ? AppColors.serviceDropout
                            : AppColors.serviceStandard,
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      // Shop items (if any)
                      if (_state.products.isNotEmpty) ...[
                        Text('TAMBAHAN PRODUK', style: AppTheme.labelCaps),
                        const SizedBox(height: 6),
                        Container(
                          constraints: const BoxConstraints(maxHeight: 180),
                          decoration: BoxDecoration(
                              border:
                                  Border.all(color: const Color(0xFFE5E5EA)),
                              borderRadius: BorderRadius.circular(8)),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _state.products.length,
                            itemBuilder: (_, i) {
                              final p = _state.products[i];
                              final qty = cart[p.id] ?? 0;
                              return ListTile(
                                dense: true,
                                title: Text(p.name,
                                    style: AppTheme.bodySmall
                                        .copyWith(fontWeight: FontWeight.w600)),
                                subtitle: Text(_fmt.format(p.price)),
                                trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (qty > 0) ...[
                                        IconButton(
                                            icon: const Icon(
                                                Icons.remove_circle_outline,
                                                size: 18),
                                            onPressed: () {
                                              set(() {
                                                qty <= 1
                                                    ? cart.remove(p.id)
                                                    : cart[p.id] = qty - 1;
                                              });
                                            }),
                                        Text('$qty',
                                            style: AppTheme.bodySmall.copyWith(
                                                fontWeight: FontWeight.bold)),
                                      ],
                                      IconButton(
                                          icon: const Icon(
                                              Icons.add_circle_outline,
                                              size: 18,
                                              color: AppColors.primary),
                                          onPressed: () {
                                            set(() {
                                              cart[p.id] = qty + 1;
                                            });
                                          }),
                                    ]),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingM),
                      ],

                      // Grand total
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        decoration: BoxDecoration(
                            color:
                                AppColors.primaryFixed.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8)),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Pembayaran:',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              Text(_fmt.format(grand),
                                  style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18)),
                            ]),
                      ),
                      const SizedBox(height: AppTheme.spacingL),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.payment),
                          label: const Text('Bayar & Simpan'),
                          onPressed: () async {
                            if (!(formKey.currentState?.validate() ?? false))
                              return;
                            if (!hasCuci && !hasKering && !hasSetrika) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Pilih minimal 1 jasa laundry')));
                              return;
                            }

                            // Confirmation dialog
                            final confirm = await showDialog<bool>(
                              context: ctx,
                              builder: (dctx) => AlertDialog(
                                backgroundColor: AppColors.surfaceCard,
                                title: Text('Konfirmasi Pembayaran',
                                    style: AppTheme.headlineMedium),
                                content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Customer: ${nameCtrl.text.trim()}',
                                          style: AppTheme.bodySmall),
                                      Text(
                                          'Kategori: ${isDropout ? "Drop Out" : "Ditempat"}',
                                          style: AppTheme.bodySmall),
                                      const Divider(),
                                      if (hasCuci)
                                        Text(
                                            'Cuci: ${_fmt.format(double.tryParse(priceCtrl['cuci']!.text) ?? 0)}',
                                            style: AppTheme.bodySmall),
                                      if (hasKering)
                                        Text(
                                            'Kering: ${_fmt.format(double.tryParse(priceCtrl['kering']!.text) ?? 0)}',
                                            style: AppTheme.bodySmall),
                                      if (hasSetrika)
                                        Text(
                                            'Setrika: ${_fmt.format(double.tryParse(priceCtrl['setrika']!.text) ?? 0)}',
                                            style: AppTheme.bodySmall),
                                      if (cart.isNotEmpty) ...[
                                        const Divider(),
                                        ...cart.entries.map((e) {
                                          final p = _state.products
                                              .firstWhere((p) => p.id == e.key);
                                          return Text(
                                              '${p.name} x${e.value}: ${_fmt.format(p.price * e.value)}',
                                              style: AppTheme.bodySmall);
                                        }),
                                      ],
                                      const Divider(),
                                      Text('TOTAL: ${_fmt.format(grand)}',
                                          style: AppTheme.headlineMedium
                                              .copyWith(
                                                  color: AppColors.primary)),
                                    ]),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dctx, false),
                                      child: const Text('Batal')),
                                  ElevatedButton(
                                      onPressed: () =>
                                          Navigator.pop(dctx, true),
                                      child: const Text('Konfirmasi')),
                                ],
                              ),
                            );
                            if (confirm != true) return;

                            final services = <Map<String, dynamic>>[];
                            if (hasCuci)
                              services.add({
                                'type': 'Cuci',
                                'details':
                                    '${isDropout ? "Drop Out" : "Ditempat"} ${weightCtrl.text}kg',
                                'price':
                                    double.tryParse(priceCtrl['cuci']!.text) ??
                                        0
                              });
                            if (hasKering)
                              services.add({
                                'type': 'Kering',
                                'details':
                                    '${isDropout ? "Drop Out" : "Ditempat"} ${weightCtrl.text}kg',
                                'price': double.tryParse(
                                        priceCtrl['kering']!.text) ??
                                    0
                              });
                            if (hasSetrika)
                              services.add({
                                'type': 'Setrika',
                                'details':
                                    '${isDropout ? "Drop Out" : "Ditempat"} ${weightCtrl.text}kg',
                                'price': double.tryParse(
                                        priceCtrl['setrika']!.text) ??
                                    0
                              });

                            final shopItems = <Map<String, dynamic>>[];
                            cart.forEach((id, qty) {
                              final p =
                                  _state.products.firstWhere((p) => p.id == id);
                              shopItems.add({
                                'id': id,
                                'name': p.name,
                                'qty': qty,
                                'price': p.price
                              });
                            });

                            await _state.addCustomerOrder(
                              customerName: nameCtrl.text.trim(),
                              services: services,
                              shopItems: shopItems,
                              totalPrice: grand,
                              containsDropout: isDropout,
                            );
                            if (ctx.mounted) {
                              SoundService.playSuccess();
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(
                                content: Text(
                                    '✓ Order ${nameCtrl.text.trim()} tersimpan! ${_fmt.format(grand)}'),
                                backgroundColor: AppColors.statusCashIn,
                              ));
                            }
                          },
                        ),
                      ),
                    ]),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _state,
          builder: (context, _) {
            final critical =
                _state.stockItems.where((s) => s.level < 0.2).toList();
                
            

            return CustomScrollView(slivers: [
              SliverToBoxAdapter(
                  child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(AppTheme.radiusXL),
                      bottomRight: Radius.circular(AppTheme.radiusXL)),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16, // Jarak horizontal
                  runSpacing:
                      16, // Jarak vertikal saat tombol turun baris di HP
                  children: [
                    // Kolom Judul Kiri
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Shift Comell',
                            style: AppTheme.headlineLargeMobile
                                .copyWith(color: AppColors.primary)),
                        Text('Kasir',
                            style: AppTheme.bodySmall
                                .copyWith(color: AppColors.onSurfaceVariant)),
                      ],
                    ),

                    // Baris Tombol Kanan (Dibungkus scroll biar aman di HP super kecil)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _HeaderBtn(
                              icon: Icons.tune,
                              label: 'Harga',
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const PricingSettingsScreen()))),
                          const SizedBox(width: 8),
                          _HeaderBtn(
                              icon: Icons.share,
                              label: 'Export',
                              onTap: _showExport),
                          const SizedBox(width: 8),
                          GestureDetector(
                              onTap: _showAddOrder,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8)),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.add,
                                          color: AppColors.onPrimary, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Order Baru',
                                        style: AppTheme.bodySmall.copyWith(
                                            color: AppColors.onPrimary,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ]),
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              )),

              const SliverToBoxAdapter(
                  child: SizedBox(height: AppTheme.spacingM)),

              // Counters
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  Expanded(
                      child: _CountCard(
                          label: 'Ditempat',
                          count: '${_state.ditempatCount}',
                          color: AppColors.serviceStandard,
                          icon: Icons.local_laundry_service)),
                  const SizedBox(width: AppTheme.spacingS),
                  Expanded(
                      child: _CountCard(
                          label: 'Drop Out',
                          count: '${_state.dropoutCount}',
                          color: AppColors.serviceDropout,
                          icon: Icons.schedule)),
                ]),
              )),

              const SliverToBoxAdapter(
                  child: SizedBox(height: AppTheme.spacingL)),

              // Cash summary
              const SliverToBoxAdapter(child: SectionHeader(title: 'Kas Toko')),
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(children: [
                  SummaryCard(
                      title: 'Total kas ',
                      value: _fmt.format(_state.totalBalance),
                      icon: Icons.account_balance,
                      iconColor: AppColors.primary),
                  const SizedBox(height: AppTheme.spacingS),
                  Row(children: [
                    Expanded(
                        child: SummaryCard(
                            title: 'Uang Masuk',
                            value: _fmt.format(_state.totalIncome),
                            icon: Icons.arrow_downward_rounded,
                            iconColor: AppColors.statusCashIn,
                            valueColor: AppColors.statusCashIn)),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                        child: SummaryCard(
                            title: 'Uang Keluar',
                            value: _fmt.format(_state.totalExpense),
                            icon: Icons.arrow_upward_rounded,
                            iconColor: AppColors.statusCashOut,
                            valueColor: AppColors.statusCashOut)),
                  ]),
                ]),
              )),

              const SliverToBoxAdapter(
                  child: SizedBox(height: AppTheme.spacingL)),

              // Customer recap
              const SliverToBoxAdapter(
                  child: SectionHeader(title: 'Pesanan Hari Ini')),
              if (_state.orders.isEmpty)
                SliverToBoxAdapter(
                    child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(children: [
                    const Icon(Icons.people_outline,
                        size: 64, color: AppColors.outlineVariant),
                    const SizedBox(height: 16),
                    Text('Belum Ada Pesanan',
                        style: AppTheme.headlineMedium
                            .copyWith(color: AppColors.outline)),
                    const SizedBox(height: 8),
                    Text('Klik "Order Baru" untuk catat pesanan customer.',
                        style: AppTheme.bodySmall
                            .copyWith(color: AppColors.onSurfaceVariant),
                        textAlign: TextAlign.center),
                  ]),
                ))
              else
                SliverList(
                    delegate: SliverChildBuilderDelegate((_, i) {
                  final o = _state.orders[i];
                  final svc = o.services
                      .map((s) => "${s['type']} (${s['details']})")
                      .join('\n');
                  final items = o.shopItems
                      .map((p) => "${p['name']} x${p['qty']}")
                      .join('\n');
                  final all =
                      [svc, items].where((s) => s.isNotEmpty).join('\n');
                  return Dismissible(
                    key: Key(o.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.statusCashOut,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: const Icon(Icons.delete, color: Colors.white, size: 28),
                    ),
                    confirmDismiss: (direction) async {
                      return await showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.surfaceCard,
                          title: Text('Hapus Orderan?', style: AppTheme.headlineMedium),
                          content: Text('Yakin mau hapus pesanan atas nama ${o.customerName}?', style: AppTheme.bodySmall),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Batal'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusCashOut),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    },
                    onDismissed: (direction) async {
                      final customerName = o.customerName;
                      await _state.deleteCustomerOrder(o.id, i);
                      SoundService.playSuccess();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('✓ Pesanan $customerName dibatalkan'),
                            backgroundColor: AppColors.statusCashOut,
                          ),
                        );
                      }
                    },
                    child: Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(o.customerName,
                                        style: AppTheme.bodySmall.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15)),
                                    Text(o.time,
                                        style: AppTheme.dataMono.copyWith(
                                            fontSize: 12,
                                            color: AppColors.onSurfaceVariant)),
                                  ]),
                              const SizedBox(height: 6),
                              Text(all, style: AppTheme.bodySmall),
                              const SizedBox(height: 10),
                              Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                        'INV-${o.id.substring(o.id.length > 4 ? o.id.length - 4 : 0)}',
                                        style: AppTheme.dataMono.copyWith(
                                            fontSize: 11,
                                            color: AppColors.outline)),
                                    Text(_fmt.format(o.totalPrice),
                                        style: AppTheme.headlineMedium.copyWith(
                                            fontSize: 15,
                                            color: AppColors.primary)),
                                  ]),
                            ]),
                      ),
                    ),
                  );
                }, childCount: _state.orders.length)),

              const SliverToBoxAdapter(
                  child: SizedBox(height: AppTheme.spacingL)),

              // Stock alert
              if (critical.isNotEmpty)
                SliverToBoxAdapter(
                    child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.spacingM),
                    decoration: BoxDecoration(
                      color: AppColors.statusCashOut.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                      border: Border.all(
                          color:
                              AppColors.statusCashOut.withValues(alpha: 0.2)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppColors.statusCashOut, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(
                              'Stok kritis: ${critical.map((e) => e.name).join(', ')}',
                              style: AppTheme.bodySmall.copyWith(
                                  color: AppColors.statusCashOut,
                                  fontWeight: FontWeight.w600))),
                    ]),
                  ),
                )),

              const SliverToBoxAdapter(
                  child: SizedBox(height: AppTheme.spacingM)),

              // 🛠️ UTILITIES (CUMA NAMPILIN GAS)
              

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ]);
          },
        ),
      ),
    );
  }
}

// ── Helper widgets ──────────────────────────────────────────────────────────

class _ServiceRow extends StatelessWidget {
  final String label;
  final bool checked;
  final TextEditingController priceController;
  final void Function(bool) onChanged;
  final Color accentColor;

  const _ServiceRow(this.label, this.checked, this.priceController,
      this.onChanged, this.accentColor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Checkbox(
            value: checked,
            onChanged: (v) => onChanged(v ?? false),
            activeColor: accentColor),
        Text(label,
            style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        Expanded(
            child: checked
                ? TextFormField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        prefixText: 'Rp ',
                        labelText: 'Harga total',
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                  )
                : const SizedBox.shrink()),
      ]),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _HeaderBtn(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(8)),
        child: Row(children: [
          Icon(icon, size: 16, color: AppColors.onSurface),
          const SizedBox(width: 4),
          Text(label,
              style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  final String label, count;
  final Color color;
  final IconData icon;
  const _CountCard(
      {required this.label,
      required this.count,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(color: const Color(0xFFE5E5EA))),
      child: Row(children: [
        Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 22, color: color)),
        const SizedBox(width: AppTheme.spacingM),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(count,
              style: AppTheme.headlineMedium
                  .copyWith(fontWeight: FontWeight.w700)),
          Text(label,
              style: AppTheme.labelCaps
                  .copyWith(color: AppColors.onSurfaceVariant)),
        ]),
      ]),
    );
  }
}