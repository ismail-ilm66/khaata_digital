import 'dart:convert';

import 'package:equatable/equatable.dart';

/// A part of Home that can be moved, hidden or added (DECISIONS #204).
enum HomeSection {
  summary,
  quickActions,
  accounts,
  attention,
  recent,
  spending,
  people,
  warranties,
  toPay,
  recurring,
  budgets;

  /// On Home until the user changes it, in this order.
  static const List<HomeSection> standard = [
    summary,
    quickActions,
    accounts,
    attention,
    recent,
  ];
}

/// A shortcut in Home's quick actions row.
enum QuickAction {
  expense,
  income,
  transfer,
  loan,
  invest;

  /// Fewer would leave the row looking broken.
  static const int fewest = 2;
}

/// Which sections Home shows and in what order, and which quick actions.
/// Stored as JSON in one setting; names it doesn't know (from a newer
/// version's backup) are skipped.
class HomeLayout extends Equatable {
  const HomeLayout({
    this.sections = HomeSection.standard,
    this.actions = QuickAction.values,
  });

  /// Shown, top to bottom.
  final List<HomeSection> sections;

  /// Shown, in [QuickAction] order.
  final List<QuickAction> actions;

  static const HomeLayout standard = HomeLayout();

  bool get isStandard => this == standard;

  /// Not on Home, in [HomeSection] order: what "Add to Home" offers.
  List<HomeSection> get hidden => [
    for (final s in HomeSection.values)
      if (!sections.contains(s)) s,
  ];

  /// [section] moved to [index] among the shown ones.
  HomeLayout move(HomeSection section, int index) {
    final list = [...sections]..remove(section);
    return _with(sections: list..insert(index.clamp(0, list.length), section));
  }

  HomeLayout hide(HomeSection section) =>
      _with(sections: [...sections]..remove(section));

  /// Added at the bottom.
  HomeLayout show(HomeSection section) => sections.contains(section)
      ? this
      : _with(sections: [...sections, section]);

  /// Turned on or off; never fewer than [QuickAction.fewest].
  HomeLayout toggle(QuickAction action) {
    final on = actions.contains(action);
    if (on && actions.length <= QuickAction.fewest) return this;
    return _with(
      actions: [
        for (final a in QuickAction.values)
          if (a == action ? !on : actions.contains(a)) a,
      ],
    );
  }

  HomeLayout _with({List<HomeSection>? sections, List<QuickAction>? actions}) =>
      HomeLayout(
        sections: List.unmodifiable(sections ?? this.sections),
        actions: List.unmodifiable(actions ?? this.actions),
      );

  String encode() => jsonEncode({
    'sections': [for (final s in sections) s.name],
    'actions': [for (final a in actions) a.name],
  });

  /// Empty or unreadable → the standard layout.
  static HomeLayout decode(String stored) {
    if (stored.isEmpty) return standard;
    try {
      final map = jsonDecode(stored) as Map<String, dynamic>;
      List<T> named<T extends Enum>(List<T> values, Object? names) {
        final byName = values.asNameMap();
        return [
          for (final n in {...?(names as List?)?.whereType<String>()})
            ?byName[n],
        ];
      }

      final actions = named(QuickAction.values, map['actions']);
      return HomeLayout(
        sections: List.unmodifiable(named(HomeSection.values, map['sections'])),
        actions: List.unmodifiable(
          actions.length < QuickAction.fewest
              ? QuickAction.values
              : [
                  for (final a in QuickAction.values)
                    if (actions.contains(a)) a,
                ],
        ),
      );
    } on Object {
      return standard;
    }
  }

  @override
  List<Object?> get props => [sections, actions];
}
