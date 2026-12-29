/// How Home's summary card looks (Settings → Appearance, #226).
enum HomeCardStyle {
  /// The brand green, with the budget ring beside net worth. The default.
  green,

  /// A deep green with a soft inner edge: In and Out in two columns, and
  /// the budget as a thin bar under a divider.
  deep;

  static HomeCardStyle decode(String stored) =>
      stored == 'deep' ? HomeCardStyle.deep : HomeCardStyle.green;
}
