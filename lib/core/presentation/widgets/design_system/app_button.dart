import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, outlined, text, destructive }
enum AppButtonSize { sm, md, lg }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.prefixIcon,
    this.suffixIcon,
    this.isLoading = false,
    this.isDisabled = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool isLoading;
  final bool isDisabled;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabled = isDisabled || isLoading || onPressed == null;

    final double height = switch (size) {
      AppButtonSize.sm => 40,
      AppButtonSize.md => 52,
      AppButtonSize.lg => 56,
    };

    final double fontSize = switch (size) {
      AppButtonSize.sm => 13,
      AppButtonSize.md => 16,
      AppButtonSize.lg => 17,
    };

    final EdgeInsets padding = switch (size) {
      AppButtonSize.sm => const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      AppButtonSize.md => const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      AppButtonSize.lg => const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    };

    Widget child = _buildContent(context, fontSize);

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

    Widget button = switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.destructive => ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(expand ? double.infinity : 0, height),
            padding: padding,
            shape: shape,
            backgroundColor: variant == AppButtonVariant.destructive ? Colors.red : theme.colorScheme.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: theme.colorScheme.onSurface.withAlpha(30),
            disabledForegroundColor: theme.colorScheme.onSurface.withAlpha(97),
            elevation: 0,
            textStyle: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: fontSize),
          ),
          child: child,
        ),
      AppButtonVariant.secondary => ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(expand ? double.infinity : 0, height),
            padding: padding,
            shape: shape,
            backgroundColor: theme.colorScheme.surfaceContainerHigh,
            foregroundColor: theme.colorScheme.onSurface,
            elevation: 0,
            textStyle: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: fontSize),
          ),
          child: child,
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: disabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(expand ? double.infinity : 0, height),
            padding: padding,
            shape: shape,
            side: BorderSide(color: disabled ? theme.colorScheme.outline.withAlpha(77) : theme.colorScheme.outline),
            foregroundColor: theme.colorScheme.onSurface,
            textStyle: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: fontSize),
          ),
          child: child,
        ),
      AppButtonVariant.text => TextButton(
          onPressed: disabled ? null : onPressed,
          style: TextButton.styleFrom(
            minimumSize: Size(0, height),
            padding: padding,
            shape: shape,
            foregroundColor: theme.colorScheme.primary,
            textStyle: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: fontSize),
          ),
          child: child,
        ),
    };

    return button;
  }

  Widget _buildContent(BuildContext context, double fontSize) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            variant == AppButtonVariant.primary || variant == AppButtonVariant.destructive
                ? Colors.white
                : Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    if (prefixIcon == null && suffixIcon == null) {
      return Text(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (prefixIcon != null) ...[prefixIcon!, const SizedBox(width: 8)],
        Text(label),
        if (suffixIcon != null) ...[const SizedBox(width: 8), suffixIcon!],
      ],
    );
  }
}
