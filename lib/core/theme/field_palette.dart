import 'package:material_ui/material_ui.dart';

/// Colours of the field app, taken from the MedicalTech V1 prototype's phone
/// layer (AXILR-167).
///
/// The brand colours ([pri], [on], [txt], [soft], [hero1], [hero2], [acc])
/// come from the company config; without one they use the prototype's
/// default "mint" set, the product's neutral look (no company colour). The
/// surfaces, ink and status colours are the prototype's and do not change
/// per company.
@immutable
class FieldPalette extends ThemeExtension<FieldPalette> {
  const FieldPalette({
    required this.pri,
    required this.on,
    required this.txt,
    required this.soft,
    required this.hero1,
    required this.hero2,
    required this.acc,
    required this.bg,
    required this.surf,
    required this.surf2,
    required this.ink,
    required this.ink7,
    required this.ink6,
    required this.ink4,
    required this.line,
    required this.line2,
    required this.line3,
    required this.neutralBg,
    required this.green,
    required this.greenBg,
    required this.amber,
    required this.amberBg,
    required this.amberInk,
    required this.amberLine,
    required this.red,
    required this.redBg,
    required this.blue,
    required this.blueBg,
    required this.violet,
    required this.violetBg,
  });

  /// Primary action and selection colour.
  final Color pri;

  /// Text and icons on [pri].
  final Color on;

  /// Brand-coloured text and icons on light surfaces (links, times).
  final Color txt;

  /// Light brand tint behind icons, avatars and steppers.
  final Color soft;

  /// Hero gradient: [hero1] is the dark base (also the tab bar), [hero2]
  /// the lighter corner.
  final Color hero1;
  final Color hero2;

  /// Accent for badges on dark surfaces.
  final Color acc;

  /// Screen background, cards and inputs, raised cards.
  final Color bg;
  final Color surf;
  final Color surf2;

  /// Text from strongest to faintest.
  final Color ink;
  final Color ink7;
  final Color ink6;
  final Color ink4;

  /// Dividers and borders from strongest to faintest is [line3], [line],
  /// [line2].
  final Color line;
  final Color line2;
  final Color line3;

  final Color neutralBg;
  final Color green;
  final Color greenBg;
  final Color amber;
  final Color amberBg;
  final Color amberInk;
  final Color amberLine;
  final Color red;
  final Color redBg;
  final Color blue;
  final Color blueBg;
  final Color violet;
  final Color violetBg;

  /// The prototype's default brand set ("mint").
  static const _mint = (
    pri: Color(0xFF1FE0B0),
    on: Color(0xFF0A1F1A),
    txt: Color(0xFF047A62),
    soft: Color(0xFFDDFBF2),
    hero1: Color(0xFF0E1B2C),
    hero2: Color(0xFF0F3B45),
    acc: Color(0xFF4D7CFF),
  );

  /// The palette for a company [brand] colour (null: the default set) and
  /// an optional [accent].
  factory FieldPalette.build({
    Color? brand,
    Color? accent,
    Brightness brightness = Brightness.light,
  }) {
    final dark = brightness == Brightness.dark;
    final pri = brand ?? _mint.pri;
    final on = brand == null
        ? _mint.on
        : (pri.computeLuminance() > 0.45
              ? const Color(0xFF0B1022)
              : Colors.white);
    final lightTxt = brand == null
        ? _mint.txt
        : (Color.lerp(
            pri,
            Colors.black,
            pri.computeLuminance() > 0.45 ? .5 : .1,
          )!);
    final hero1 = brand == null
        ? _mint.hero1
        : Color.lerp(const Color(0xFF0E1B2C), pri, .1)!;
    final hero2 = brand == null
        ? _mint.hero2
        : Color.lerp(const Color(0xFF0E1B2C), pri, .45)!;
    final base = dark ? _dark : _light;
    return FieldPalette(
      pri: pri,
      on: on,
      txt: dark ? Color.lerp(pri, Colors.white, .38)! : lightTxt,
      soft: dark
          ? Color.lerp(base.surf, pri, .22)!
          : (brand == null ? _mint.soft : Color.lerp(Colors.white, pri, .16)!),
      hero1: hero1,
      hero2: hero2,
      acc: accent ?? _mint.acc,
      bg: base.bg,
      surf: base.surf,
      surf2: base.surf2,
      ink: base.ink,
      ink7: base.ink7,
      ink6: base.ink6,
      ink4: base.ink4,
      line: base.line,
      line2: base.line2,
      line3: base.line3,
      neutralBg: base.neutralBg,
      green: base.green,
      greenBg: base.greenBg,
      amber: base.amber,
      amberBg: base.amberBg,
      amberInk: base.amberInk,
      amberLine: base.amberLine,
      red: base.red,
      redBg: base.redBg,
      blue: base.blue,
      blueBg: base.blueBg,
      violet: base.violet,
      violetBg: base.violetBg,
    );
  }

  static const _light = (
    bg: Color(0xFFF3F5F9),
    surf: Color(0xFFFFFFFF),
    surf2: Color(0xFFF8FAFC),
    ink: Color(0xFF0F172A),
    ink7: Color(0xFF334155),
    ink6: Color(0xFF475569),
    ink4: Color(0xFF94A3B8),
    line: Color(0xFFE2E8F0),
    line2: Color(0xFFEEF2F4),
    line3: Color(0xFFCBD5E1),
    neutralBg: Color(0xFFF1F5F9),
    green: Color(0xFF15803D),
    greenBg: Color(0xFFDCFCE7),
    amber: Color(0xFFB45309),
    amberBg: Color(0xFFFEF3C7),
    amberInk: Color(0xFF92400E),
    amberLine: Color(0xFFFDE68A),
    red: Color(0xFFB91C1C),
    redBg: Color(0xFFFEE2E2),
    blue: Color(0xFF1D4ED8),
    blueBg: Color(0xFFDBEAFE),
    violet: Color(0xFF6D28D9),
    violetBg: Color(0xFFEDE9FE),
  );

  static const _dark = (
    bg: Color(0xFF0A0F14),
    surf: Color(0xFF121A21),
    surf2: Color(0xFF18222B),
    ink: Color(0xFFE7EDF3),
    ink7: Color(0xFFC7D1DB),
    ink6: Color(0xFF97A6B6),
    ink4: Color(0xFF64748B),
    line: Color(0xFF24313C),
    line2: Color(0xFF1C2731),
    line3: Color(0xFF3A4856),
    neutralBg: Color(0xFF1F2A34),
    green: Color(0xFF4ADE80),
    greenBg: Color(0x2922C55E),
    amber: Color(0xFFFBBF24),
    amberBg: Color(0x24FBBF24),
    amberInk: Color(0xFFFCD34D),
    amberLine: Color(0x4DFBBF24),
    red: Color(0xFFF87171),
    redBg: Color(0x29F87171),
    blue: Color(0xFF60A5FA),
    blueBg: Color(0x2960A5FA),
    violet: Color(0xFFA78BFA),
    violetBg: Color(0x2EA78BFA),
  );

  /// The palette of the nearest theme; the default set when none is
  /// installed (e.g. a bare widget test).
  static FieldPalette of(BuildContext context) =>
      Theme.of(context).extension<FieldPalette>() ?? FieldPalette.build();

  /// Soft shadow under cards, as in the prototype.
  List<BoxShadow> get cardShadow => const [
    BoxShadow(color: Color(0x0D0F172A), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(
      color: Color(0x2E0F172A),
      blurRadius: 20,
      spreadRadius: -12,
      offset: Offset(0, 6),
    ),
  ];

  @override
  FieldPalette copyWith() => this;

  @override
  FieldPalette lerp(FieldPalette? other, double t) =>
      other == null || t < .5 ? this : other;
}

/// Short hand: `context.palette`.
extension FieldPaletteContext on BuildContext {
  FieldPalette get palette => FieldPalette.of(this);
}
