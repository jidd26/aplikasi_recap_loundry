import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../widgets/summary_card.dart';
import '../widgets/section_header.dart';
import '../widgets/transaction_tile.dart';
import '../services/laundry_state.dart';

class CashScreen extends StatefulWidget {
  const CashScreen({super.key});

  @override
  State<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  final _state = LaundryState();
  final _formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  void _showAddTransactionSheet() {
    final formKey = GlobalKey<FormState>();
    String title = '';
    String subtitle = '';
    double amount = 0;
    bool isIncome = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXL)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppTheme.marginMobile,
                AppTheme.spacingM,
                AppTheme.marginMobile,
                MediaQuery.of(context).viewInsets.bottom + AppTheme.marginMobile,
              ),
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
                            color: AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      Text('Tambah Transaksi Kas', style: AppTheme.headlineMedium),
                      const SizedBox(height: AppTheme.spacingM),
                      
                      // Title
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Nama Transaksi',
                          hintText: 'Contoh: Beli Pewangi, Kas Masuk',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty ? 'Nama transaksi harus diisi' : null,
                        onSaved: (value) => title = value?.trim() ?? '',
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      // Subtitle / Detail
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Keterangan',
                          hintText: 'Contoh: Toko ABC, Tunai',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty ? 'Keterangan harus diisi' : null,
                        onSaved: (value) => subtitle = value?.trim() ?? '',
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      // Amount
                      TextFormField(
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Nominal (Rp)',
                          hintText: 'Contoh: 50000',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Nominal harus diisi';
                          if (double.tryParse(value) == null) return 'Nominal harus berupa angka';
                          return null;
                        },
                        onSaved: (value) => amount = double.tryParse(value ?? '0') ?? 0,
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      // Income/Expense Type
                      Text('JENIS ALIRAN KAS', style: AppTheme.labelCaps),
                      const SizedBox(height: AppTheme.spacingS),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Uang Masuk'),
                              selected: isIncome,
                              selectedColor: AppColors.statusCashIn.withValues(alpha: 0.2),
                              labelStyle: TextStyle(
                                color: isIncome ? AppColors.statusCashIn : AppColors.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (selected) {
                                if (selected) {
                                  setSheetState(() => isIncome = true);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingS),
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Uang Keluar'),
                              selected: !isIncome,
                              selectedColor: AppColors.statusCashOut.withValues(alpha: 0.2),
                              labelStyle: TextStyle(
                                color: !isIncome ? AppColors.statusCashOut : AppColors.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (selected) {
                                if (selected) {
                                  setSheetState(() => isIncome = false);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingL),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState?.validate() ?? false) {
                              formKey.currentState?.save();
                              
                              _state.addTransaction(
                                title: title,
                                subtitle: subtitle,
                                amount: amount,
                                isIncome: isIncome,
                              );
                              
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Transaksi kas berhasil dicatat!'),
                                  backgroundColor: isIncome ? AppColors.statusCashIn : AppColors.statusCashOut,
                                ),
                              );
                            }
                          },
                          child: const Text('Catat Transaksi'),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Helper Widget untuk Swipe-to-Delete Transaksi
  Widget _buildDismissibleTransaction(dynamic t) {
    return Dismissible(
      key: Key(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: AppColors.statusCashOut,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surfaceCard,
            title: Text('Hapus Transaksi?', style: AppTheme.headlineMedium),
            content: Text(
                'Yakin mau hapus data "${t.title}"?\n\nSaldo kas toko akan otomatis disesuaikan kembali.',
                style: AppTheme.bodySmall),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.statusCashOut),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Hapus', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) async {
        final title = t.title;
        await _state.deleteTransaction(t.id);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✓ Transaksi "$title" berhasil dihapus!'),
              backgroundColor: AppColors.statusCashOut,
            ),
          );
        }
      },
      child: TransactionTile(
        title: t.title,
        subtitle: t.subtitle,
        amount: _formatter.format(t.amount).replaceAll('Rp ', ''),
        time: t.time,
        isIncome: t.isIncome,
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
          builder: (context, child) {
            // Group transactions by date representation
            final todayTx = _state.transactions
                .where((t) => DateUtils.isSameDay(t.date, DateTime.now()))
                .toList();
            final yesterdayTx = _state.transactions
                .where((t) => DateUtils.isSameDay(
                    t.date, DateTime.now().subtract(const Duration(days: 1))))
                .toList();
            final otherTx = _state.transactions
                .where((t) =>
                    !DateUtils.isSameDay(t.date, DateTime.now()) &&
                    !DateUtils.isSameDay(t.date, DateTime.now().subtract(const Duration(days: 1))))
                .toList();

            return ListView(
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
                      Text('Arus Kas', style: AppTheme.headlineLargeMobile),
                      const SizedBox(height: 4),
                      Text('Pantau & catat uang masuk dan keluar toko.',
                          style: AppTheme.bodySmall
                              .copyWith(color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spacingM),

                // Balance cards
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.marginMobile),
                  child: Column(
                    children: [
                      SummaryCard(
                        title: 'Total Saldo',
                        value: _formatter.format(_state.totalBalance),
                        icon: Icons.account_balance,
                        iconColor: AppColors.primary,
                      ),
                      const SizedBox(height: AppTheme.spacingS),
                      Row(
                        children: [
                          Expanded(
                            child: SummaryCard(
                              title: 'Uang Masuk',
                              value: _formatter.format(_state.totalIncome),
                              icon: Icons.arrow_downward_rounded,
                              iconColor: AppColors.statusCashIn,
                              valueColor: AppColors.statusCashIn,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingS),
                          Expanded(
                            child: SummaryCard(
                              title: 'Uang Keluar',
                              value: _formatter.format(_state.totalExpense),
                              icon: Icons.arrow_upward_rounded,
                              iconColor: AppColors.statusCashOut,
                              valueColor: AppColors.statusCashOut,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spacingL),

                // Transaction History
                const SectionHeader(title: 'Riwayat Transaksi (Geser untuk hapus)'),

                if (_state.transactions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long_outlined,
                            size: 64, color: AppColors.outlineVariant),
                        const SizedBox(height: 16),
                        Text(
                          'Belum Ada Transaksi',
                          style: AppTheme.headlineMedium.copyWith(color: AppColors.outline),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Klik tombol (+) di kanan bawah untuk mencatat kas masuk atau keluar pertama Anda.',
                          style: AppTheme.bodySmall.copyWith(color: AppColors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else ...[
                  // Today's Group
                  if (todayTx.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.marginMobile),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                          border: Border.all(color: const Color(0xFFE5E5EA)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                              child: Text('Hari Ini',
                                  style: AppTheme.labelCaps.copyWith(
                                      color: AppColors.onSurfaceVariant)),
                            ),
                            for (final t in todayTx)
                              _buildDismissibleTransaction(t),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                  ],

                  // Yesterday's Group
                  if (yesterdayTx.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.marginMobile),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                          border: Border.all(color: const Color(0xFFE5E5EA)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                              child: Text('Kemarin',
                                  style: AppTheme.labelCaps.copyWith(
                                      color: AppColors.onSurfaceVariant)),
                            ),
                            for (final t in yesterdayTx)
                              _buildDismissibleTransaction(t),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                  ],

                  // Older Group
                  if (otherTx.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.marginMobile),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                          border: Border.all(color: const Color(0xFFE5E5EA)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                              child: Text('Sebelumnya',
                                  style: AppTheme.labelCaps.copyWith(
                                      color: AppColors.onSurfaceVariant)),
                            ),
                            for (final t in otherTx)
                              _buildDismissibleTransaction(t),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],

                const SizedBox(height: AppTheme.spacingXXL),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTransactionSheet,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.onPrimary),
      ),
    );
  }
}