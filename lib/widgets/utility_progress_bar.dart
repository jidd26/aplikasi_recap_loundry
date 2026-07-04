import 'package:flutter/material.dart';
import '../theme.dart';

/// Utility progress indicator bar for gas, water, electricity tracking.
/// Uses status-utility orange color with horizontal progress per Stitch design.
class UtilityProgressBar extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final double progress; // 0.0 to 1.0
  final IconData icon;
  final Color? color;
  final String? statusText;

  const UtilityProgressBar({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.progress,
    required this.icon,
    this.color,
    this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    final barColor = color ?? AppColors.statusUtility;
    final isLow = progress < 0.25;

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
                ),
                child: Icon(icon, size: 20, color: barColor),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: Text(
                  label,
                  style: AppTheme.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$value $unit',
                style: AppTheme.dataMono.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isLow ? AppColors.statusCashOut : AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(
                isLow ? AppColors.statusCashOut : barColor,
              ),
            ),
          ),
          if (statusText != null) ...[
            const SizedBox(height: AppTheme.spacingS),
            Row(
              children: [
                if (isLow)
                  const Icon(Icons.warning_amber_rounded,
                      size: 14, color: AppColors.statusCashOut),
                if (isLow) const SizedBox(width: 4),
                Text(
                  statusText!,
                  style: AppTheme.labelCaps.copyWith(
                    color: isLow ? AppColors.statusCashOut : AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
