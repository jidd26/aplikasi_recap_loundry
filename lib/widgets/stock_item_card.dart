import 'package:flutter/material.dart';
import '../theme.dart';

/// Stock item card for supplies (detergen, softener, etc.)
/// Shows stock level, unit, and restock indicator per Stitch design.
class StockItemCard extends StatelessWidget {
  final String name;
  final String stock;
  final String unit;
  final double level; // 0.0 to 1.0
  final IconData icon;
  final VoidCallback? onTap;
  
  // Fitur Baru: Callback untuk Edit dan Hapus
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const StockItemCard({
    super.key,
    required this.name,
    required this.stock,
    required this.unit,
    required this.level,
    required this.icon,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  Color get _levelColor {
    if (level < 0.2) return AppColors.statusCashOut;
    if (level < 0.5) return AppColors.statusUtility;
    return AppColors.statusCashIn;
  }

  String get _statusLabel {
    if (level < 0.2) return 'KRITIS';
    if (level < 0.5) return 'RENDAH';
    return 'AMAN';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // 👇 const dihapus di sini
        padding: EdgeInsets.only(
          left: AppTheme.spacingM,
          top: AppTheme.spacingM,
          bottom: AppTheme.spacingM,
          // Kurangi padding kanan dikit biar ikon titik tiganya pas
          right: AppTheme.spacingS, 
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(color: const Color(0xFFE5E5EA)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
                // 👇 const dihapus di sini
                SizedBox(width: AppTheme.spacingS),
                Expanded(
                  child: Text(
                    name,
                    style: AppTheme.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // Status pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _levelColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    _statusLabel,
                    style: AppTheme.labelCaps.copyWith(
                      color: _levelColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                
                // Menu Edit & Hapus (Titik Tiga)
                if (onEdit != null || onDelete != null)
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.more_vert,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                    onSelected: (value) {
                      if (value == 'edit') onEdit?.call();
                      if (value == 'delete') onDelete?.call();
                    },
                    itemBuilder: (context) => [
                      if (onEdit != null)
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 18),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                      if (onDelete != null)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 18, color: Colors.red),
                              SizedBox(width: 8),
                              Text(
                                'Hapus',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            
            // Bungkus sisa konten dengan Padding biar sejajar sama konten di atas
            // 👇 const dihapus di sini
            Padding(
              padding: EdgeInsets.only(right: AppTheme.spacingS),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 👇 const dihapus di sini
                  SizedBox(height: AppTheme.spacingS),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        stock,
                        style: AppTheme.headlineMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          unit,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 👇 const dihapus di sini
                  SizedBox(height: AppTheme.spacingS),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    child: LinearProgressIndicator(
                      value: level,
                      minHeight: 6,
                      backgroundColor: AppColors.surfaceContainerHigh,
                      valueColor: AlwaysStoppedAnimation<Color>(_levelColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}