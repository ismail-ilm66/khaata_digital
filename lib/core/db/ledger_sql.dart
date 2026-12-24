/// The one definition of how a transaction row (aliased `t`) moves money.
/// Every balance query composes these, so the sign rules live in one place.
abstract final class LedgerSql {
  /// Effect on the source account (`t.account_id`): income and adjustments
  /// add (adjustments are signed); expenses and outgoing transfers subtract.
  static const String sourceDelta =
      "CASE t.type WHEN 'income' THEN t.amount_minor "
      "WHEN 'adjustment' THEN t.amount_minor "
      'ELSE -t.amount_minor END';

  /// Credit to a transfer's destination (`t.to_account_id`), in the
  /// destination's currency when the transfer crossed currencies.
  static const String destinationCredit =
      'COALESCE(t.to_amount_minor, t.amount_minor)';

  /// Udhaar effect on a person: money I gave (expense) is owed to me (+),
  /// money I received (income) is owed by me (−).
  static const String personDelta =
      "CASE t.type WHEN 'expense' THEN t.amount_minor "
      "WHEN 'income' THEN -t.amount_minor ELSE 0 END";

  /// A write-off's effect on a person (row aliased `w`): it cancels that
  /// much of the balance, so + (owed to me) and − (I owed) both move to 0.
  static const String writeOffDelta = '-w.amount_minor';

  static const String live = 't.deleted_at IS NULL';

  /// " AND t.occurred_at < …" (or [alias]) for balances as they stood just before
  /// [at]; empty for now. Inlined: it is an integer, never user text.
  static String before(DateTime? at, {String alias = 't'}) => at == null
      ? ''
      : ' AND $alias.occurred_at < ${at.toUtc().millisecondsSinceEpoch}';
}
