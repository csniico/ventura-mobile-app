import 'package:flutter/material.dart';

// ── App Color Tokens ──────────────────────────────────────────────────────────

@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.scaffoldBase,  // app background
    required this.surfaceBase,   // card/surface background
    required this.subtleBorder,  // border/divider edge
    required this.iconMuted,     // inactive icon/label tint
    required this.tabActive,     // active tab/accent
    required this.tabInactive,   // inactive tab
    required this.avatarAccent,  // avatar accent
    required this.playerAccent,  // media/player accent
    required this.success,       // success state
    required this.warning,       // warning state
    required this.info,          // info state
  });

  final Color scaffoldBase;
  final Color surfaceBase;
  final Color subtleBorder;
  final Color iconMuted;
  final Color tabActive;
  final Color tabInactive;
  final Color avatarAccent;
  final Color playerAccent;
  final Color success;
  final Color warning;
  final Color info;

  @override
  AppColorTokens copyWith({
    Color? scaffoldBase,
    Color? surfaceBase,
    Color? subtleBorder,
    Color? iconMuted,
    Color? tabActive,
    Color? tabInactive,
    Color? avatarAccent,
    Color? playerAccent,
    Color? success,
    Color? warning,
    Color? info,
  }) =>
      AppColorTokens(
        scaffoldBase: scaffoldBase ?? this.scaffoldBase,
        surfaceBase: surfaceBase ?? this.surfaceBase,
        subtleBorder: subtleBorder ?? this.subtleBorder,
        iconMuted: iconMuted ?? this.iconMuted,
        tabActive: tabActive ?? this.tabActive,
        tabInactive: tabInactive ?? this.tabInactive,
        avatarAccent: avatarAccent ?? this.avatarAccent,
        playerAccent: playerAccent ?? this.playerAccent,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        info: info ?? this.info,
      );

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      scaffoldBase: Color.lerp(scaffoldBase, other.scaffoldBase, t)!,
      surfaceBase: Color.lerp(surfaceBase, other.surfaceBase, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
      iconMuted: Color.lerp(iconMuted, other.iconMuted, t)!,
      tabActive: Color.lerp(tabActive, other.tabActive, t)!,
      tabInactive: Color.lerp(tabInactive, other.tabInactive, t)!,
      avatarAccent: Color.lerp(avatarAccent, other.avatarAccent, t)!,
      playerAccent: Color.lerp(playerAccent, other.playerAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

// ── App Shape Tokens ──────────────────────────────────────────────────────────

@immutable
class AppShapeTokens extends ThemeExtension<AppShapeTokens> {
  const AppShapeTokens({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.pill,
  });

  final double xs;   // 8  – tight elements
  final double sm;   // 10 – small fields, small chips
  final double md;   // 12 – inputs, buttons
  final double lg;   // 16 – cards
  final double xl;   // 20 – sheets, dialogs
  final double pill; // 999 – pills, full-round chips

  BorderRadius get xsBR  => BorderRadius.circular(xs);
  BorderRadius get smBR  => BorderRadius.circular(sm);
  BorderRadius get mdBR  => BorderRadius.circular(md);
  BorderRadius get lgBR  => BorderRadius.circular(lg);
  BorderRadius get xlBR  => BorderRadius.circular(xl);
  BorderRadius get pillBR => BorderRadius.circular(pill);

  @override
  AppShapeTokens copyWith({double? xs, double? sm, double? md, double? lg, double? xl, double? pill}) =>
      AppShapeTokens(xs: xs ?? this.xs, sm: sm ?? this.sm, md: md ?? this.md, lg: lg ?? this.lg, xl: xl ?? this.xl, pill: pill ?? this.pill);

  @override
  AppShapeTokens lerp(ThemeExtension<AppShapeTokens>? other, double t) {
    if (other is! AppShapeTokens) return this;
    return AppShapeTokens(
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      pill: lerpDouble(pill, other.pill, t)!,
    );
  }
}

// ── App Spacing Tokens ────────────────────────────────────────────────────────

@immutable
class AppSpacingTokens extends ThemeExtension<AppSpacingTokens> {
  const AppSpacingTokens({
    required this.s4,
    required this.s8,
    required this.s12,
    required this.s16,
    required this.s20,
    required this.s24,
    required this.s32,
    required this.s40,
    required this.s48,
  });

  final double s4;
  final double s8;
  final double s12;
  final double s16;
  final double s20;
  final double s24;
  final double s32;
  final double s40;
  final double s48;

  EdgeInsets get screenH => EdgeInsets.symmetric(horizontal: s16);
  EdgeInsets get cardPad => EdgeInsets.all(s16);
  EdgeInsets get inputPad => EdgeInsets.symmetric(horizontal: s16, vertical: s16);
  EdgeInsets get buttonPad => EdgeInsets.symmetric(horizontal: s16, vertical: s16);
  EdgeInsets get chipPad => EdgeInsets.symmetric(horizontal: s8, vertical: s4);

  @override
  AppSpacingTokens copyWith({double? s4, double? s8, double? s12, double? s16, double? s20, double? s24, double? s32, double? s40, double? s48}) =>
      AppSpacingTokens(s4: s4 ?? this.s4, s8: s8 ?? this.s8, s12: s12 ?? this.s12, s16: s16 ?? this.s16, s20: s20 ?? this.s20, s24: s24 ?? this.s24, s32: s32 ?? this.s32, s40: s40 ?? this.s40, s48: s48 ?? this.s48);

  @override
  AppSpacingTokens lerp(ThemeExtension<AppSpacingTokens>? other, double t) {
    if (other is! AppSpacingTokens) return this;
    return AppSpacingTokens(
      s4: lerpDouble(s4, other.s4, t)!, s8: lerpDouble(s8, other.s8, t)!, s12: lerpDouble(s12, other.s12, t)!,
      s16: lerpDouble(s16, other.s16, t)!, s20: lerpDouble(s20, other.s20, t)!, s24: lerpDouble(s24, other.s24, t)!,
      s32: lerpDouble(s32, other.s32, t)!, s40: lerpDouble(s40, other.s40, t)!, s48: lerpDouble(s48, other.s48, t)!,
    );
  }
}

// ── App Icon Size Tokens ──────────────────────────────────────────────────────

@immutable
class AppIconSizeTokens extends ThemeExtension<AppIconSizeTokens> {
  const AppIconSizeTokens({
    required this.xs,
    required this.sm,
    required this.md,
    required this.def,
    required this.lg,
    required this.xl,
    required this.hero,
  });

  final double xs;   // 16
  final double sm;   // 18
  final double md;   // 20 – inline field icons
  final double def;  // 22 – default
  final double lg;   // 24 – nav selected
  final double xl;   // 28 – app bar
  final double hero; // 32 – feature icons

  @override
  AppIconSizeTokens copyWith({double? xs, double? sm, double? md, double? def, double? lg, double? xl, double? hero}) =>
      AppIconSizeTokens(xs: xs ?? this.xs, sm: sm ?? this.sm, md: md ?? this.md, def: def ?? this.def, lg: lg ?? this.lg, xl: xl ?? this.xl, hero: hero ?? this.hero);

  @override
  AppIconSizeTokens lerp(ThemeExtension<AppIconSizeTokens>? other, double t) {
    if (other is! AppIconSizeTokens) return this;
    return AppIconSizeTokens(
      xs: lerpDouble(xs, other.xs, t)!, sm: lerpDouble(sm, other.sm, t)!, md: lerpDouble(md, other.md, t)!,
      def: lerpDouble(def, other.def, t)!, lg: lerpDouble(lg, other.lg, t)!, xl: lerpDouble(xl, other.xl, t)!,
      hero: lerpDouble(hero, other.hero, t)!,
    );
  }
}

// ── App Component Size Tokens ─────────────────────────────────────────────────

@immutable
class AppComponentTokens extends ThemeExtension<AppComponentTokens> {
  const AppComponentTokens({
    required this.buttonHeight,
    required this.inputHeight,
    required this.appBarIconSize,
    required this.navIconSelected,
    required this.navIconUnselected,
    required this.chipHeight,
    required this.listItemMinHeight,
  });

  final double buttonHeight;        // 52
  final double inputHeight;         // 52
  final double appBarIconSize;      // 28
  final double navIconSelected;     // 24
  final double navIconUnselected;   // 22
  final double chipHeight;          // 32
  final double listItemMinHeight;   // 56

  @override
  AppComponentTokens copyWith({double? buttonHeight, double? inputHeight, double? appBarIconSize, double? navIconSelected, double? navIconUnselected, double? chipHeight, double? listItemMinHeight}) =>
      AppComponentTokens(
        buttonHeight: buttonHeight ?? this.buttonHeight,
        inputHeight: inputHeight ?? this.inputHeight,
        appBarIconSize: appBarIconSize ?? this.appBarIconSize,
        navIconSelected: navIconSelected ?? this.navIconSelected,
        navIconUnselected: navIconUnselected ?? this.navIconUnselected,
        chipHeight: chipHeight ?? this.chipHeight,
        listItemMinHeight: listItemMinHeight ?? this.listItemMinHeight,
      );

  @override
  AppComponentTokens lerp(ThemeExtension<AppComponentTokens>? other, double t) {
    if (other is! AppComponentTokens) return this;
    return AppComponentTokens(
      buttonHeight: lerpDouble(buttonHeight, other.buttonHeight, t)!,
      inputHeight: lerpDouble(inputHeight, other.inputHeight, t)!,
      appBarIconSize: lerpDouble(appBarIconSize, other.appBarIconSize, t)!,
      navIconSelected: lerpDouble(navIconSelected, other.navIconSelected, t)!,
      navIconUnselected: lerpDouble(navIconUnselected, other.navIconUnselected, t)!,
      chipHeight: lerpDouble(chipHeight, other.chipHeight, t)!,
      listItemMinHeight: lerpDouble(listItemMinHeight, other.listItemMinHeight, t)!,
    );
  }
}

// ── Convenience extension on BuildContext ─────────────────────────────────────

extension AppThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  AppColorTokens get appColors => Theme.of(this).extension<AppColorTokens>()!;
  AppShapeTokens get appShape => Theme.of(this).extension<AppShapeTokens>()!;
  AppSpacingTokens get appSpacing => Theme.of(this).extension<AppSpacingTokens>()!;
  AppIconSizeTokens get appIconSizes => Theme.of(this).extension<AppIconSizeTokens>()!;
  AppComponentTokens get appComponents => Theme.of(this).extension<AppComponentTokens>()!;
}

double? lerpDouble(double a, double b, double t) => a + (b - a) * t;
