import 'package:equatable/equatable.dart';

/// One of the team's other apps, listed on More (DECISIONS #191). Edited
/// at runtime in the admin panel (Firestore `apps`).
class PromotedApp extends Equatable {
  const PromotedApp({
    required this.id,
    required this.names,
    this.taglines = const {},
    this.icon = '',
    this.android = '',
    this.ios = '',
    this.order = 0,
    this.visible = true,
  });

  final String id;

  /// By language code ("en", "ur"…); English stands in for the rest.
  final Map<String, String> names;
  final Map<String, String> taglines;

  /// The icon's web address; empty shows the name's first letter.
  final String icon;

  /// Store pages: Google Play and the App Store.
  final String android;
  final String ios;
  final int order;
  final bool visible;

  /// Kharcha's own listing, never promoted to itself.
  static const self = 'com.expensetracker.kharcha';

  String name(String language) => _pick(names, language);
  String tagline(String language) => _pick(taglines, language);
  String link({required bool ios}) => ios ? this.ios : android;

  static String _pick(Map<String, String> texts, String language) {
    for (final t in [texts[language], texts['en'], ...texts.values]) {
      if (t != null && t.trim().isNotEmpty) return t.trim();
    }
    return '';
  }

  /// What More lists: visible apps with a name and a store page for this
  /// phone, Kharcha left out, in the panel's order.
  static List<PromotedApp> shown(
    Iterable<PromotedApp> apps, {
    required bool ios,
  }) =>
      [
        for (final a in apps)
          if (a.visible &&
              a.name('en').isNotEmpty &&
              a.link(ios: ios).startsWith('https://') &&
              !a.link(ios: ios).contains(self))
            a,
      ]..sort((a, b) {
        final byOrder = a.order.compareTo(b.order);
        return byOrder != 0 ? byOrder : a.name('en').compareTo(b.name('en'));
      });

  /// From a Firestore document; whatever is missing or malformed is empty.
  factory PromotedApp.fromMap(String id, Map<String, Object?> d) {
    Map<String, String> texts(Object? v) => switch (v) {
      final Map<Object?, Object?> m => {
        for (final MapEntry(:key, :value) in m.entries)
          if (key is String && value is String) key: value,
      },
      final String s => {'en': s},
      _ => const {},
    };
    String text(Object? v) => v is String ? v.trim() : '';
    return PromotedApp(
      id: id,
      names: texts(d['name']),
      taglines: texts(d['tagline']),
      icon: text(d['icon']),
      android: text(d['android']),
      ios: text(d['ios']),
      order: d['order'] is num ? (d['order']! as num).toInt() : 0,
      visible: d['visible'] != false,
    );
  }

  @override
  List<Object?> get props => [
    id,
    names,
    taglines,
    icon,
    android,
    ios,
    order,
    visible,
  ];
}

/// The list, live, and opening a store page.
abstract class PromotedApps {
  /// Every app as stored; empty offline before the first load, or on error.
  Stream<List<PromotedApp>> watch();

  Future<void> open(String link);
}
