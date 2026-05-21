import 'package:flutter/material.dart';

enum AppIconSize { xs, sm, md, def, lg, xl, hero }

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.sizeToken = AppIconSize.def,
    this.color,
    this.size,
  });

  final IconData icon;
  final AppIconSize sizeToken;
  final Color? color;
  final double? size;

  static double sizeFor(AppIconSize token) => switch (token) {
    AppIconSize.xs   => 16,
    AppIconSize.sm   => 18,
    AppIconSize.md   => 20,
    AppIconSize.def  => 22,
    AppIconSize.lg   => 24,
    AppIconSize.xl   => 28,
    AppIconSize.hero => 32,
  };

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size ?? sizeFor(sizeToken),
      color: color,
    );
  }
}
