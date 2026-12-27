import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/app_theme.dart';

double _contrast(Color a, Color b) {
  final light = a.computeLuminance() + 0.05;
  final dark = b.computeLuminance() + 0.05;
  return light > dark ? light / dark : dark / light;
}

void main() {
  for (final theme in [AppTheme.light, AppTheme.dark]) {
    final colors = theme.colorScheme;
    test('text and icons stand out in the ${colors.brightness.name} theme', () {
      for (final text in [
        colors.onSurface,
        colors.onSurfaceVariant,
        colors.secondary,
        colors.tertiary,
      ]) {
        expect(_contrast(text, colors.surface), greaterThan(4.5));
      }
      expect(
        _contrast(colors.onSecondaryContainer, colors.secondaryContainer),
        greaterThan(4.5),
      );
      // Icons and the ring, which are large.
      for (final (a, b) in [
        (colors.onPrimary, colors.primary),
        (colors.onError, colors.error),
        (colors.primary, colors.surface),
      ]) {
        expect(_contrast(a, b), greaterThan(3));
      }
    });
  }
}
