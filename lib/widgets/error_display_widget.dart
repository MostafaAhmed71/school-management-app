import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// ويدجت لعرض رسائل الخطأ بشكل جميل ومفهوم
class ErrorDisplayWidget extends StatelessWidget {
  final String? errorMessage;
  final VoidCallback? onDismiss;
  final bool showIcon;
  final bool showCloseButton;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const ErrorDisplayWidget({
    super.key,
    this.errorMessage,
    this.onDismiss,
    this.showIcon = true,
    this.showCloseButton = true,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    if (errorMessage == null || errorMessage!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.errorColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.errorColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIcon) ...[
            const Icon(
              Icons.error_outline,
              color: AppTheme.errorColor,
              size: 24,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'خطأ',
                  style: AppTheme.bodyStyle.copyWith(
                    color: AppTheme.errorColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  errorMessage!,
                  style: AppTheme.bodyStyle.copyWith(
                    color: AppTheme.errorColor.withValues(alpha: 0.8),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (showCloseButton && onDismiss != null) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(
                  Icons.close,
                  color: AppTheme.errorColor,
                  size: 20,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ويدجت لعرض رسائل النجاح
class SuccessDisplayWidget extends StatelessWidget {
  final String? successMessage;
  final VoidCallback? onDismiss;
  final bool showIcon;
  final bool showCloseButton;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const SuccessDisplayWidget({
    super.key,
    this.successMessage,
    this.onDismiss,
    this.showIcon = true,
    this.showCloseButton = true,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    if (successMessage == null || successMessage!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.successColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.successColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIcon) ...[
            const Icon(
              Icons.check_circle_outline,
              color: AppTheme.successColor,
              size: 24,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نجح',
                  style: AppTheme.bodyStyle.copyWith(
                    color: AppTheme.successColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  successMessage!,
                  style: AppTheme.bodyStyle.copyWith(
                    color: AppTheme.successColor.withValues(alpha: 0.8),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (showCloseButton && onDismiss != null) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(
                  Icons.close,
                  color: AppTheme.successColor,
                  size: 20,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ويدجت لعرض رسائل التحذير
class WarningDisplayWidget extends StatelessWidget {
  final String? warningMessage;
  final VoidCallback? onDismiss;
  final bool showIcon;
  final bool showCloseButton;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const WarningDisplayWidget({
    super.key,
    this.warningMessage,
    this.onDismiss,
    this.showIcon = true,
    this.showCloseButton = true,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    if (warningMessage == null || warningMessage!.isEmpty) {
      return const SizedBox.shrink();
    }

    const warningColor = Colors.orange;

    return Container(
      width: double.infinity,
      margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warningColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: warningColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: warningColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIcon) ...[
            const Icon(
              Icons.warning_outlined,
              color: warningColor,
              size: 24,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تحذير',
                  style: AppTheme.bodyStyle.copyWith(
                    color: warningColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  warningMessage!,
                  style: AppTheme.bodyStyle.copyWith(
                    color: warningColor.withValues(alpha: 0.8),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (showCloseButton && onDismiss != null) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(
                  Icons.close,
                  color: warningColor,
                  size: 20,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
