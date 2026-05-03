// lib/core/widgets/custom_button.dart
// DragonFist — Reusable primary button with loading state.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.outlined = false,
    this.small = false,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool outlined;
  final bool small;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.dragonRed;
    final fg = foregroundColor ?? Colors.white;
    final h = small ? 40.0 : 52.0;

    Widget child = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: small ? 16 : 20),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: small
                    ? AppTextStyles.labelMedium(color: fg)
                    : AppTextStyles.labelLarge(color: fg),
              ),
            ],
          );

    final style = outlined
        ? OutlinedButton.styleFrom(
            foregroundColor: bg,
            side: BorderSide(color: bg, width: 1.5),
            minimumSize: Size(width ?? double.infinity, h),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          )
        : ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            disabledBackgroundColor: bg.withValues(alpha: 0.5),
            minimumSize: Size(width ?? double.infinity, h),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          );

    return SizedBox(
      width: width,
      child: outlined
          ? OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: style,
              child: child,
            )
          : ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: style,
              child: child,
            ),
    ).animate().fadeIn(duration: 200.ms);
  }
}
