import 'package:flutter/material.dart';

/// The Strumento colours: two materials (a grey body that holds the controls, a
/// white sheet that holds the record), four tones and one lamp. The lamp is the
/// only colour with a meaning (something needs a decision); amber is reserved
/// for the one key that adds or saves. Values are the boards' (spec devilteo911/budgetti#57).
@immutable
class StrumentoTokens extends ThemeExtension<StrumentoTokens> {
  const StrumentoTokens({
    required this.body,
    required this.tile,
    required this.screen,
    required this.sheet,
    required this.ink,
    required this.soft,
    required this.lamp,
    required this.lampText,
    required this.amber,
    required this.onAmber,
    required this.keyFace,
    required this.onKey,
    required this.track,
  });

  /// The grey body: the page behind everything.
  final Color body;

  /// A field of a module, one step off the body.
  final Color tile;

  /// The figure panel of the instrument.
  final Color screen;

  /// The white sheet that holds the record.
  final Color sheet;

  /// Text, and the dark key.
  final Color ink;

  /// Secondary text.
  final Color soft;

  /// The orange lamp.
  final Color lamp;

  /// The lamp used as text: darker on the light body, where [lamp] would not read.
  final Color lampText;

  /// The key that adds or saves.
  final Color amber;

  /// The label on the amber key: dark in both themes (the dark theme's ink is light).
  final Color onAmber;

  /// The face of a dark key: the round keys, the irreversible bar button and a
  /// switch's knob. Lighter than the ink in dark, so it still stands off the body.
  final Color keyFace;

  /// The icon or label on a [keyFace].
  final Color onKey;

  /// What a field, a chip or a quiet key is on the white sheet: the ink a
  /// seventh of the way in. [tile] is the same step on the grey body.
  Color get sheetTile => Color.alphaBlend(ink.withValues(alpha: 0.07), sheet);

  /// The lower edge of an amber key: its own colour, a tenth darker.
  Color get amberEdge => Color.lerp(amber, const Color(0xFF000000), 0.1)!;

  /// The groove of a switch that is off.
  final Color track;

  /// A selected chip or segment: the ink face with body-coloured text, so it
  /// stays visible in both themes.
  Color get inverseFace => ink;
  Color get inverseText => body;

  static const light = StrumentoTokens(
    body: Color(0xFFE8E8E5),
    tile: Color(0xFFDCDCD8),
    screen: Color(0xFFFFFFFF),
    sheet: Color(0xFFFFFFFF),
    ink: Color(0xFF1D1D1F),
    soft: Color(0xFF5C5C61),
    lamp: Color(0xFFF0541C),
    lampText: Color(0xFFA83508),
    amber: Color(0xFFF1B42F),
    onAmber: Color(0xFF1D1D1F),
    keyFace: Color(0xFF2E2E32),
    onKey: Color(0xFFF2F2EF),
    track: Color(0xFFC4C4C2),
  );

  static const dark = StrumentoTokens(
    body: Color(0xFF1C1C1E),
    tile: Color(0xFF2A2A2C),
    screen: Color(0xFF0F0F10),
    sheet: Color(0xFF29292B),
    ink: Color(0xFFF2F2EF),
    soft: Color(0xFF98989D),
    lamp: Color(0xFFFF6A2E),
    // The lamp already reads as text on the dark surfaces.
    lampText: Color(0xFFFF6A2E),
    amber: Color(0xFFF1B42F),
    onAmber: Color(0xFF1D1D1F),
    keyFace: Color(0xFF3C3C40),
    onKey: Color(0xFFF2F2EF),
    track: Color(0xFF3C3C3E),
  );

  /// The tokens of the ambient theme. A theme built without them (a bare
  /// `ThemeData` in a test) reads as the plain light or dark set.
  static StrumentoTokens of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<StrumentoTokens>() ?? (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  StrumentoTokens copyWith({
    Color? body,
    Color? tile,
    Color? screen,
    Color? sheet,
    Color? ink,
    Color? soft,
    Color? lamp,
    Color? lampText,
    Color? amber,
    Color? onAmber,
    Color? keyFace,
    Color? onKey,
    Color? track,
  }) =>
      StrumentoTokens(
        body: body ?? this.body,
        tile: tile ?? this.tile,
        screen: screen ?? this.screen,
        sheet: sheet ?? this.sheet,
        ink: ink ?? this.ink,
        soft: soft ?? this.soft,
        lamp: lamp ?? this.lamp,
        lampText: lampText ?? this.lampText,
        amber: amber ?? this.amber,
        onAmber: onAmber ?? this.onAmber,
        keyFace: keyFace ?? this.keyFace,
        onKey: onKey ?? this.onKey,
        track: track ?? this.track,
      );

  @override
  StrumentoTokens lerp(ThemeExtension<StrumentoTokens>? other, double t) {
    if (other is! StrumentoTokens) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return StrumentoTokens(
      body: mix(body, other.body),
      tile: mix(tile, other.tile),
      screen: mix(screen, other.screen),
      sheet: mix(sheet, other.sheet),
      ink: mix(ink, other.ink),
      soft: mix(soft, other.soft),
      lamp: mix(lamp, other.lamp),
      lampText: mix(lampText, other.lampText),
      amber: mix(amber, other.amber),
      onAmber: mix(onAmber, other.onAmber),
      keyFace: mix(keyFace, other.keyFace),
      onKey: mix(onKey, other.onKey),
      track: mix(track, other.track),
    );
  }
}

/// Geist at the boards' sizes ("Testo" in Componenti, "Una sola famiglia" in
/// Regole). No colour: a style takes the ink from the theme, or the caller's
/// `copyWith(color: …)` for soft text. Figures are tabular, and the big ones are
/// thin: they weigh by size, not by thickness. Nothing below 12.
class StrumentoText {
  StrumentoText._();

  static const _tabular = [FontFeature.tabularFigures()];

  static const family = 'Geist';

  static const _base = TextStyle(fontFamily: family, fontFeatures: _tabular);

  /// The figure of a display (the instrument's panel). The boards disagree on the
  /// Home balance: Componenti draws 62, Regole says "66 sottile". 62 until the
  /// Home ticket settles it on the device.
  static final figure = _base.copyWith(fontSize: 62, fontWeight: FontWeight.w300);

  /// The figure of the sheet.
  static final figureSheet = _base.copyWith(fontSize: 46, fontWeight: FontWeight.w300);

  /// The big figure of a board's display (the Home, Aggiungi, Rate, Da ricevere…).
  static final figureHero = figureSheet.copyWith(
    fontSize: 72,
    letterSpacing: -3.6,
    height: 1,
  );

  /// The figure of a display on the boards that set it at 62: a hair larger (63)
  /// and tracked at -5 %, not Rate's 72 (measured on the boards: "1.240,00" is
  /// 217 to 222 px wide on *Prima le scadenze* / *Una scadenza*, "41.000" 178 on
  /// *L'anno prima*, which 63 reproduces within 2 px). Partita IVA's displays,
  /// Conti and Modifica conto.
  static final figureBoard = figure.copyWith(fontSize: 63, letterSpacing: -3.15);

  /// The title of a screen.
  static final title = _base.copyWith(fontSize: 34, fontWeight: FontWeight.w600);

  /// A name in a display.
  static final name = _base.copyWith(fontSize: 21, fontWeight: FontWeight.w600);

  /// The heading of a section.
  static final section = _base.copyWith(fontSize: 19, fontWeight: FontWeight.w600);

  /// A value, a row.
  static final value = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w500);

  /// Running text.
  static final text = _base.copyWith(fontSize: 15, fontWeight: FontWeight.w400);

  /// A detail under a row.
  static final detail = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w400);

  /// A label.
  static final label = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w400);

  /// What Material calls `labelLarge`: the label of a button, a chip, a segment.
  /// The boards draw those as bar buttons and keys (a later ticket); until then
  /// the old widgets keep Material's size, in Geist.
  static final control = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w500);
}
