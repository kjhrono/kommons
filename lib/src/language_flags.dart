import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'shell_strings.dart';

// -----------------------------------------------------------------------------
// The language picker as a row of flags: one tap switches the language.
//
// The flags are painted, not emoji: emoji flags do not render on Windows and
// on many web/Linux setups, and an icon font would need its own asset. Their
// colours are the flags' own, so they are literal on purpose (the shell's
// theme inks cannot express a flag).
// -----------------------------------------------------------------------------

/// A small painted flag for [language] (3:2, rounded, outlined so white
/// stripes stay visible on a light background).
class ShellLanguageFlag extends StatelessWidget {
  const ShellLanguageFlag(this.language, {super.key, this.width = 36});

  final ShellLanguage language;
  final double width;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outlineVariant;
    return Container(
      width: width,
      height: width * 2 / 3,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(painter: _FlagPainter(language)),
    );
  }
}

class _FlagPainter extends CustomPainter {
  _FlagPainter(this.language);

  final ShellLanguage language;

  static const _white = Color(0xffffffff);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    void rect(double x, double y, double rw, double rh, int argb) => canvas
        .drawRect(Rect.fromLTWH(x, y, rw, rh), Paint()..color = Color(argb));
    void vertical(List<int> colors) {
      for (var i = 0; i < 3; i++) {
        rect(w * i / 3, 0, w / 3 + 0.5, h, colors[i]);
      }
    }

    switch (language) {
      case ShellLanguage.italiano:
        vertical(const [0xff009246, 0xffffffff, 0xffce2b37]);
      case ShellLanguage.francais:
        vertical(const [0xff0055a4, 0xffffffff, 0xffef4135]);
      case ShellLanguage.deutsch:
        rect(0, 0, w, h / 3 + 0.5, 0xff000000);
        rect(0, h / 3, w, h / 3 + 0.5, 0xffdd0000);
        rect(0, h * 2 / 3, w, h / 3, 0xffffce00);
      case ShellLanguage.espanol:
        rect(0, 0, w, h, 0xffaa151b);
        rect(0, h / 4, w, h / 2, 0xfff1bf00);
      case ShellLanguage.english:
        _unionJack(canvas, size);
    }
  }

  /// The Union Jack, simplified to read at icon size: blue field, white and
  /// red diagonals, white-bordered red cross.
  void _unionJack(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xff012169));
    final diagonal = math.sqrt(w * w + h * h);
    Paint stroke(Color c, double width) => Paint()
      ..color = c
      ..strokeWidth = width;
    final white = stroke(_white, diagonal * 0.12);
    final red = stroke(const Color(0xffc8102e), diagonal * 0.045);
    for (final paint in [white, red]) {
      canvas.drawLine(Offset.zero, Offset(w, h), paint);
      canvas.drawLine(Offset(w, 0), Offset(0, h), paint);
    }
    canvas.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h / 3),
        Paint()..color = _white);
    canvas.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: h / 3, height: h),
        Paint()..color = _white);
    const redCross = Color(0xffc8102e);
    canvas.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h / 5),
        Paint()..color = redCross);
    canvas.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: h / 5, height: h),
        Paint()..color = redCross);
  }

  @override
  bool shouldRepaint(_FlagPainter oldDelegate) =>
      oldDelegate.language != language;
}

/// The settings card: one flag per language, tap to switch. The current
/// language is outlined and named under its flag.
class LanguageFlagPicker extends StatelessWidget {
  const LanguageFlagPicker({super.key});

  /// Short labels under the flags, in [ShellLanguage] order.
  static const _codes = {
    ShellLanguage.english: 'ENG',
    ShellLanguage.italiano: 'ITA',
    ShellLanguage.deutsch: 'GER',
    ShellLanguage.francais: 'FRA',
    ShellLanguage.espanol: 'SPA',
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appLocale,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        // Unset means English, the effective language.
        final current = appLocale.value ?? ShellLanguage.english;
        return Card(
          key: const ValueKey('language-tile'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final language in ShellLanguage.values)
                  Semantics(
                    button: true,
                    selected: language == current,
                    label: language.nativeName,
                    excludeSemantics: true,
                    child: Tooltip(
                      message: language.nativeName,
                      child: InkWell(
                        key: ValueKey('language-${language.code}'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => appLocale.setLanguage(language),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              width: 2,
                              color: language == current
                                  ? scheme.primary
                                  : Colors.transparent,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ShellLanguageFlag(language),
                              const SizedBox(height: 4),
                              Text(
                                _codes[language]!,
                                style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 1,
                                  fontWeight: language == current
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: language == current
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
