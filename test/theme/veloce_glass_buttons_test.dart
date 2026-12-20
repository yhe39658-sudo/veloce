import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/theme/app_theme.dart';

import '../utils/contrast_test_util.dart';

/// v1.10.0 真机截图回归：暗色下描边按钮是黑字看不见、全局 CircleBorder 把
/// 主按钮挤成小圆裁掉文字。这里锁住修好的主题语义。
void main() {
  final data = veloceOrangeTheme.toThemeData();

  test('Veloce 的 ColorScheme.primary 是橙色交互色，不再是背景黑', () {
    expect(data.colorScheme.primary, VeloceBrand.orange);
    expect(data.colorScheme.onPrimary, veloceOrangeTheme.onAccentColor);
    expect(data.colorScheme.secondary, VeloceBrand.orange);
    expect(data.scaffoldBackgroundColor, VeloceBrand.black);
  });

  test('主按钮语义色对比度足够：橙底近黑字 / 卡底暖白字', () {
    final primaryContrast = ContrastTestUtil.contrastRatio(
      data.colorScheme.onPrimary,
      data.colorScheme.primary,
    );
    expect(primaryContrast, greaterThanOrEqualTo(4.5));
    final cardTextContrast = ContrastTestUtil.contrastRatio(
      VeloceBrand.warmWhite,
      VeloceBrand.raisedSurface,
    );
    expect(cardTextContrast, greaterThanOrEqualTo(4.5));
  });

  test('全局 ElevatedButton 不再 CircleBorder，有可读的前景/背景色', () {
    final style = data.elevatedButtonTheme.style!;
    final shape = style.shape!.resolve(<WidgetState>{});
    expect(shape, isA<StadiumBorder>());
    expect(shape, isNot(isA<CircleBorder>()));
    expect(
      style.foregroundColor!.resolve(<WidgetState>{}),
      VeloceBrand.warmWhite,
    );
    expect(
      style.backgroundColor!.resolve(<WidgetState>{}),
      VeloceBrand.raisedSurface,
    );
    expect(style.minimumSize!.resolve(<WidgetState>{})!.height, 52);
  });

  test('OutlinedButton 是暖白字（不是 colorScheme.primary 黑字）', () {
    final style = data.outlinedButtonTheme.style!;
    final foreground = style.foregroundColor!.resolve(<WidgetState>{});
    expect(foreground, VeloceBrand.warmWhite);
    expect(
      ContrastTestUtil.contrastRatio(foreground!, VeloceBrand.raisedSurface),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('TextButton 用橙色交互色，其它默认按钮也有前景色', () {
    expect(
      data.textButtonTheme.style!.foregroundColor!.resolve(<WidgetState>{}),
      VeloceBrand.orange,
    );
    expect(
      data.iconButtonTheme.style!.foregroundColor!.resolve(<WidgetState>{}),
      VeloceBrand.warmWhite,
    );
  });

  test('全局字号收回常用层级，大号数字留给计时/数据组件', () {
    expect(data.textTheme.displayLarge!.fontSize, 56);
    expect(data.textTheme.titleLarge!.fontSize, 17);
    expect(data.textTheme.bodyMedium!.fontSize, 14);
  });
}
