import 'package:material_ui/material_ui.dart';

/// Text in each language the BE sends, e.g. `{'en': ..., 'ar': ...}`.
Map<String, String> _texts(Object? raw) => {
  if (raw is Map<String, Object?>)
    for (final e in raw.entries)
      if (e.value is String) e.key: e.value! as String,
};

String _pick(Map<String, String> texts, Locale locale, String fallback) =>
    texts[locale.languageCode] ??
    texts['en'] ??
    texts.values.firstOrNull ??
    fallback;

/// One slide of a deck.
@immutable
class DeckSlide {
  const DeckSlide({this.titles = const {}, this.subtitles = const {}});

  final Map<String, String> titles;
  final Map<String, String> subtitles;

  String title(Locale locale) => _pick(titles, locale, '');
  String subtitle(Locale locale) => _pick(subtitles, locale, '');

  static DeckSlide? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final titles = _texts(json['title']);
    if (titles.isEmpty) return null;
    return DeckSlide(titles: titles, subtitles: _texts(json['subtitle']));
  }
}

/// A product's presentation from the BE deck library, pulled at sync as a
/// `deck` record so it is on the phone without a connection (AXILR-112).
@immutable
class Deck {
  const Deck({
    required this.id,
    required this.productId,
    required this.names,
    required this.slides,
  });

  final String id;
  final String productId;
  final Map<String, String> names;
  final List<DeckSlide> slides;

  String name(Locale locale) => _pick(names, locale, id);

  /// A pulled `deck` record; null when it has no product or no slides.
  static Deck? fromJson(String id, Map<String, Object?> json) {
    final product = json['productId'];
    final slides = [
      if (json['slides'] case final List<Object?> l)
        for (final s in l) ?DeckSlide.fromJson(s),
    ];
    if (product is! String || slides.isEmpty) return null;
    return Deck(
      id: id,
      productId: product,
      names: _texts(json['name']),
      slides: slides,
    );
  }
}

/// Seconds per slide of two presentations of one deck, added slide by
/// slide (a deck shown twice in a visit counts both times).
List<int> addSlideSeconds(List<int> a, List<int> b) => [
  for (var i = 0; i < (a.length > b.length ? a.length : b.length); i++)
    (i < a.length ? a[i] : 0) + (i < b.length ? b[i] : 0),
];
