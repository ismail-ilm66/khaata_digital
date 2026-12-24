import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../core/error/app_failure.dart';
import '../../people/domain/person.dart';
import '../domain/account.dart';

sealed class AccountsEvent {
  const AccountsEvent();
}

final class AccountsStarted extends AccountsEvent {
  const AccountsStarted();
}

final class AccountsReordered extends AccountsEvent {
  const AccountsReordered(this.oldIndex, this.newIndex);
  final int oldIndex;
  final int newIndex;
}

final class AccountArchived extends AccountsEvent {
  const AccountArchived(this.id);
  final String id;
}

final class AccountUnarchived extends AccountsEvent {
  const AccountUnarchived(this.id);
  final String id;
}

class AccountsState extends Equatable {
  const AccountsState({
    this.overview = AccountsOverview.empty,
    this.archived = const [],
    this.people = PeopleOverview.empty,
    this.loading = true,
    this.duplicateName,
  });

  final AccountsOverview overview;
  final List<Account> archived;

  /// For net worth, which counts loans unless the user said not to.
  final PeopleOverview people;
  final bool loading;

  /// Set when an unarchive failed because the name is taken.
  final String? duplicateName;

  AccountsState copyWith({
    AccountsOverview? overview,
    List<Account>? archived,
    PeopleOverview? people,
    bool? loading,
    String? Function()? duplicateName,
  }) => AccountsState(
    overview: overview ?? this.overview,
    archived: archived ?? this.archived,
    people: people ?? this.people,
    loading: loading ?? this.loading,
    duplicateName: duplicateName != null ? duplicateName() : this.duplicateName,
  );

  @override
  List<Object?> get props => [
    overview,
    archived,
    people,
    loading,
    duplicateName,
  ];
}

/// The Accounts screen: list, reorder, archive (spec 3.2 #5).
@injectable
class AccountsBloc extends Bloc<AccountsEvent, AccountsState> {
  AccountsBloc(this._repo, this._people) : super(const AccountsState()) {
    on<AccountsStarted>(
      (e, emit) =>
          emit.forEach<(AccountsOverview, List<Account>, PeopleOverview)>(
            _repo
                .watchOverview()
                .combineLatest(_repo.watchArchived(), (a, b) => (a, b))
                .combineLatest(
                  _people.watchOverview(),
                  (ab, p) => (ab.$1, ab.$2, p),
                ),
            onData: (d) => state.copyWith(
              overview: d.$1,
              archived: d.$2,
              people: d.$3,
              loading: false,
            ),
          ),
    );
    on<AccountsReordered>(_onReorder);
    on<AccountArchived>((e, emit) => _repo.archive(e.id));
    on<AccountUnarchived>((e, emit) async {
      try {
        await _repo.unarchive(e.id);
      } on DuplicateNameFailure catch (f) {
        emit(state.copyWith(duplicateName: () => f.name));
        emit(state.copyWith(duplicateName: () => null));
      }
    });
  }

  final AccountsRepository _repo;
  final PeopleRepository _people;

  /// Moves the row immediately (so the drag feels instant), then persists.
  Future<void> _onReorder(
    AccountsReordered e,
    Emitter<AccountsState> emit,
  ) async {
    final list = [...state.overview.accounts];
    final moved = list.removeAt(e.oldIndex);
    list.insert(e.newIndex > e.oldIndex ? e.newIndex - 1 : e.newIndex, moved);
    emit(
      state.copyWith(
        overview: AccountsOverview(
          accounts: list,
          netWorth: state.overview.netWorth,
        ),
      ),
    );
    await _repo.reorder([for (final s in list) s.account.id]);
  }
}
