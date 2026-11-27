import 'package:equatable/equatable.dart';

/// One line of an entry split across categories (DECISIONS #159): which
/// category and how much of the total. [id] is the stored part, when
/// editing one.
class CategoryLine extends Equatable {
  const CategoryLine({this.id, this.categoryId, this.minor = 0});

  final String? id;
  final String? categoryId;
  final int minor;

  bool get isComplete => categoryId != null && minor > 0;

  CategoryLine copyWith({String? Function()? categoryId, int? minor}) =>
      CategoryLine(
        id: id,
        categoryId: categoryId != null ? categoryId() : this.categoryId,
        minor: minor ?? this.minor,
      );

  @override
  List<Object?> get props => [id, categoryId, minor];
}

/// What's left of [totalMinor] once [lines] are assigned (negative when
/// they add up to more).
int leftToAssign(int totalMinor, List<CategoryLine> lines) =>
    totalMinor - lines.fold(0, (sum, l) => sum + l.minor);

/// The first line takes what the others leave ([auto] until the user
/// types its amount), never below zero.
List<CategoryLine> balanceFirst(int totalMinor, List<CategoryLine> lines) {
  if (lines.isEmpty) return lines;
  final rest = lines.skip(1).fold(0, (sum, l) => sum + l.minor);
  final first = (totalMinor - rest).clamp(0, totalMinor);
  return [lines.first.copyWith(minor: first), ...lines.skip(1)];
}
