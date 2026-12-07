import 'package:flutter/material.dart';
import 'services/app_settings.dart';

/// The app's three looks, matching Settings > Appearance on the ERP website:
///   minimal – black, white and soft greys (default)
///   classic – the earlier colourful indigo design, unchanged
///   custom  – the school's own colour and banner gradient
abstract final class AppLook {
  static const classicPrimary = Color(0xFF4F46E5);
  static const ink = Color(0xFF15151A);

  static String get style {
    try {
      return AppSettings.instance.uiStyle;
    } catch (_) {
      return 'minimal';
    }
  }

  static bool get isClassic => style == 'classic';

  /// Main accent: buttons, selected tabs, links and small highlights.
  static Color get primary => switch (style) {
        'classic' => classicPrimary,
        'custom' => readable(Color(AppSettings.instance.customAccent)),
        _ => ink,
      };

  /// Colours of the big banner cards (white text sits on them, so they are always dark).
  static List<Color> get heroColors => switch (style) {
        'custom' => kLookGradients[AppSettings.instance.customGradient
                .clamp(0, kLookGradients.length - 1)]
            .colors(readable(Color(AppSettings.instance.customAccent))),
        _ => const [Color(0xFF15151A), Color(0xFF2B2B33)],
      };

  /// Every gradient in the app passes through here. Classic keeps it as designed;
  /// dark banner gradients take the look's banner colours, light ones become soft greys
  /// (minimal) or a light tint of the school colour (custom).
  static LinearGradient gradient(LinearGradient g) {
    if (isClassic) return g;
    final light = g.colors.map((c) => c.computeLuminance()).reduce((a, b) => a + b) / g.colors.length > 0.5;
    if (!light) {
      return LinearGradient(begin: g.begin, end: g.end, colors: heroColors);
    }
    final tint = style == 'custom'
        ? Color.lerp(primary, Colors.white, .9)!
        : const Color(0xFFF3F3F5);
    return LinearGradient(begin: g.begin, end: g.end, colors: [tint, Color.lerp(tint, Colors.white, .5)!]);
  }

  /// Darkens a colour that is too light for white text on it.
  static Color readable(Color c) {
    var color = c;
    for (var i = 0; i < 20 && 1.05 / (color.computeLuminance() + .05) < 4.5; i++) {
      color = Color.lerp(color, Colors.black, .12)!;
    }
    return color;
  }
}

/// A banner gradient choice for the custom look.
class LookGradient {
  const LookGradient(this.name, this._colors);
  final String name;
  final List<Color>? _colors;

  /// `null` colours means "made from the school colour".
  List<Color> colors(Color accent) =>
      _colors ?? [Color.lerp(accent, Colors.black, .45)!, accent];
}

const kLookGradients = <LookGradient>[
  LookGradient('From my colour', null),
  LookGradient('Midnight', [Color(0xFF0F172A), Color(0xFF312E81), Color(0xFF4F46E5)]),
  LookGradient('Ocean', [Color(0xFF0C4A6E), Color(0xFF0369A1), Color(0xFF0E7490)]),
  LookGradient('Forest', [Color(0xFF052E16), Color(0xFF166534), Color(0xFF15803D)]),
  LookGradient('Sunset', [Color(0xFF7C2D12), Color(0xFFC2410C), Color(0xFFB45309)]),
  LookGradient('Berry', [Color(0xFF4C0519), Color(0xFF9F1239), Color(0xFFBE185D)]),
  LookGradient('Graphite', [Color(0xFF15151A), Color(0xFF3A3A44)]),
];

const kLookAccents = <int>[
  0xFF15151A, 0xFF4F46E5, 0xFF2563EB, 0xFF0F766E, 0xFF15803D,
  0xFF9F1239, 0xFFC4141B, 0xFFC2410C, 0xFF7E22CE, 0xFF1E3A8A,
];
