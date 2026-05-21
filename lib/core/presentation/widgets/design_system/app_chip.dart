import 'package:flutter/material.dart';

enum AppChipVariant { filled, outlined, soft }
enum AppChipSize { sm, md }

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.variant = AppChipVariant.soft,
    this.size = AppChipSize.md,
    this.icon,
    this.selected = false,
    this.onTap,
    this.color,
  });

  final String label;
  final AppChipVariant variant;
  final AppChipSize size;
  final Widget? icon;
  final bool selected;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = color ?? theme.colorScheme.primary;

    final double height = size == AppChipSize.sm ? 28 : 34;
    final double fontSize = size == AppChipSize.sm ? 12 : 13;
    final EdgeInsets padding = size == AppChipSize.sm
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 12, vertical: 6);

    final Color bg = switch (variant) {
      AppChipVariant.filled  => selected ? primary : theme.colorScheme.surfaceContainerHigh,
      AppChipVariant.outlined => Colors.transparent,
      AppChipVariant.soft    => selected ? primary.withAlpha(26) : theme.colorScheme.surfaceContainerHigh,
    };

    final Color fg = switch (variant) {
      AppChipVariant.filled  => selected ? Colors.white : theme.colorScheme.onSurface,
      AppChipVariant.outlined => selected ? primary : theme.colorScheme.onSurface,
      AppChipVariant.soft    => selected ? primary : theme.colorScheme.onSurface,
    };

    final Color border = switch (variant) {
      AppChipVariant.filled   => Colors.transparent,
      AppChipVariant.outlined => selected ? primary : theme.dividerColor,
      AppChipVariant.soft     => selected ? primary.withAlpha(77) : theme.dividerColor,
    };

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              IconTheme(data: IconThemeData(color: fg, size: 14), child: icon!),
              const SizedBox(width: 4),
            ],
            Text(label, style: TextStyle(color: fg, fontSize: fontSize, fontWeight: FontWeight.w500, fontFamily: 'Inter')),
          ],
        ),
      ),
    );
  }
}
