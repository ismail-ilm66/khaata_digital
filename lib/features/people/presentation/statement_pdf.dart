import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:qr/qr.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/pdf/image_pdf.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../rating/data/rating_prompt.dart';
import '../domain/person.dart';
import '../domain/person_statement.dart';

/// The person's statement as an A4 PDF (DECISIONS #178): Kharcha's mark,
/// the totals, then every row with the balance after it; "Made with
/// Kharcha" and a QR code to the Play listing on every page. [me] is the
/// user's name for the other person to read; empty = "you".
Future<Uint8List> statementPdf(
  PersonStatement statement, {
  required AppLocalizations l,
  required String me,
  required ui.FlutterView view,
  DateTime? now,
}) async {
  final today = now ?? DateTime.now();
  final logo = await _logo();
  final qr = QrImage(
    QrCode.fromData(
      data: playListingUrl,
      errorCorrectLevel: QrErrorCorrectLevel.M,
    ),
  );
  final style = _Style(
    l: l,
    me: me.trim(),
    locale: l.localeName,
    today: today,
    logo: logo,
    qr: qr,
  );
  final specs = paginate(statement);
  final pages = [
    for (final (i, spec) in specs.indexed)
      _Page(
        statement: statement,
        spec: spec,
        style: style,
        number: i + 1,
        total: specs.length,
      ),
  ];
  return imagePdf(
    pages,
    view: view,
    title: '${statement.person.name} · ${l.pdfStatement}',
  );
}

Future<ui.Image> _logo() async {
  final data = await rootBundle.load('assets/splash/mark.png');
  final codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(),
    targetWidth: 96,
  );
  return (await codec.getNextFrame()).image;
}

// Fixed heights (points) for every block, so pages split exactly.
const double _margin = 36;
const double _top = 30;
const double _headerH = 50;
const double _partyH = 68;
const double _tilesH = 54;
const double _notesH = 22;
const double _gapH = 16;
const double _tableHeadH = 24;
const double _rowH = 32;
const double _footerH = 56;
const double _bodyH = 841.89 - _top - _footerH;

/// One page: a section's first page carries the name and totals, later
/// pages a short header. [rows] index into the section's rows; the
/// brought-forward line (when there is one) leads the section's first
/// page.
class StatementPageSpec {
  const StatementPageSpec(this.section, this.first, this.rows);

  final int section;
  final bool first;
  final List<int> rows;
}

/// Splits [statement] into pages: each currency starts a new page.
List<StatementPageSpec> paginate(PersonStatement statement) {
  final pages = <StatementPageSpec>[];
  for (final (i, s) in statement.sections.indexed) {
    final notes = !s.writtenOff.isZero || !s.forgiven.isZero;
    final firstFixed =
        _headerH +
        _partyH +
        _tilesH +
        (notes ? _notesH : 0) +
        _gapH +
        _tableHeadH;
    const laterFixed = _headerH + _gapH + _tableHeadH;
    var first = ((_bodyH - firstFixed) / _rowH).floor();
    if (!s.broughtForward.isZero) first--;
    final later = ((_bodyH - laterFixed) / _rowH).floor();
    var next = 0;
    var isFirst = true;
    do {
      final take = isFirst ? first : later;
      final end = (next + take).clamp(0, s.rows.length);
      pages.add(
        StatementPageSpec(i, isFirst, [for (var r = next; r < end; r++) r]),
      );
      next = end;
      isFirst = false;
    } while (next < s.rows.length);
  }
  return pages;
}

class _Style {
  _Style({
    required this.l,
    required this.me,
    required this.locale,
    required this.today,
    required this.logo,
    required this.qr,
  });

  final AppLocalizations l;
  final String me;
  final String locale;
  final DateTime today;
  final ui.Image logo;
  final QrImage qr;

  static const brand = AppColors.brandGreen;
  static final ink = AppColors.light.ink;
  static final muted = AppColors.light.inkMuted;
  static final line = AppColors.light.line;
  static final paper = AppColors.light.paper;
  static final danger = AppColors.light.danger;

  late final dir = Bidi.isRtlLanguage(locale)
      ? TextDirection.rtl
      : TextDirection.ltr;

  /// A fixed line height, so the blocks' fixed heights hold whatever the
  /// font's metrics; Urdu's Nastaliq needs the most room. The locale
  /// steers the phone's font fallback to the right script's font.
  TextStyle text(double size, FontWeight w, [Color? color]) =>
      AppTypography.weighted(
        size,
        w,
        height: dir == TextDirection.rtl ? 1.75 : 1.3,
      ).copyWith(
        color: color ?? ink,
        fontFeatures: AppTypography.tabular,
        leadingDistribution: TextLeadingDistribution.even,
        locale: Locale(locale),
      );

  String day(DateTime d) => DateFormat('d MMM y', locale).format(d.toLocal());

  /// "Rs 3,000"; negative (I owe them) with a minus.
  String money(Money m) => const MoneyFormat().format(m);

  /// The bare number for table columns.
  String number(Money m) {
    final p = const MoneyFormat().parts(m);
    return '${p.sign}${p.number}';
  }

  /// Who owes whom, without the amount.
  String standing(Person person, Money balance) {
    final name = person.name;
    if (balance.isZero) return l.settled;
    if (balance.isPositive) {
      return me.isEmpty ? l.pdfOwesYou(name) : l.pdfOwesMe(name, me);
    }
    return me.isEmpty ? l.pdfYouOwe(name) : l.pdfMeOwes(me, name);
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.statement,
    required this.spec,
    required this.style,
    required this.number,
    required this.total,
  });

  final PersonStatement statement;
  final StatementPageSpec spec;
  final _Style style;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final s = statement.sections[spec.section];
    final notes = [
      if (!s.writtenOff.isZero)
        '${style.l.writtenOff} ${style.money(s.writtenOff)}',
      if (!s.forgiven.isZero) '${style.l.forgiven} ${style.money(s.forgiven)}',
    ];
    return Directionality(
      textDirection: style.dir,
      child: DefaultTextStyle(
        style: style.text(9, FontWeight.w500),
        child: SizedBox.fromSize(
          size: a4,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: Stack(
              children: [
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF14965C), Color(0xFF0A5A37)],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(_margin, _top, _margin, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: _headerH,
                        child: _Header(statement, style, compact: !spec.first),
                      ),
                      if (spec.first) ...[
                        SizedBox(
                          height: _partyH,
                          child: _Party(statement.person, style),
                        ),
                        SizedBox(
                          height: _tilesH,
                          child: _Tiles(statement.person, s, style),
                        ),
                        if (notes.isNotEmpty)
                          SizedBox(
                            height: _notesH,
                            child: Align(
                              alignment: AlignmentDirectional.bottomStart,
                              child: Text(
                                notes.join('  ·  '),
                                style: style.text(
                                  8.5,
                                  FontWeight.w500,
                                  _Style.muted,
                                ),
                              ),
                            ),
                          ),
                      ],
                      const SizedBox(height: _gapH),
                      SizedBox(height: _tableHeadH, child: _TableHead(style)),
                      if (spec.first && !s.broughtForward.isZero)
                        _Row.forward(statement, s, style),
                      for (final r in spec.rows) _Row(s.rows[r], style),
                    ],
                  ),
                ),
                Positioned(
                  left: _margin,
                  right: _margin,
                  bottom: 0,
                  height: _footerH,
                  child: _Footer(style, number: number, total: total),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo(this.style, {required this.size});

  final _Style style;
  final double size;

  @override
  Widget build(BuildContext context) => RawImage(
    image: style.logo,
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
  );
}

class _Header extends StatelessWidget {
  const _Header(this.statement, this.style, {required this.compact});

  final PersonStatement statement;
  final _Style style;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = style.l;
    final span = statement.span(style.today);
    final period = span == null
        ? l.allTime
        : '${style.day(span.$1)} – ${style.day(span.$2)}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Logo(style, size: 22),
        const SizedBox(width: 7),
        Text('Kharcha', style: style.text(15, FontWeight.w800)),
        if (compact) ...[
          const SizedBox(width: 14),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                statement.person.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.text(12, FontWeight.w700, _Style.muted),
              ),
            ),
          ),
        ],
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              l.pdfStatement.toUpperCase(),
              style: style
                  .text(10, FontWeight.w800)
                  .copyWith(letterSpacing: 0.8),
            ),
            const SizedBox(height: 2),
            Text(period, style: style.text(8.5, FontWeight.w500, _Style.muted)),
            Text(
              l.pdfMadeOn(style.day(style.today)),
              style: style.text(8.5, FontWeight.w500, _Style.muted),
            ),
          ],
        ),
      ],
    );
  }
}

class _Party extends StatelessWidget {
  const _Party(this.person, this.style);

  final Person person;
  final _Style style;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text(
        person.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.text(22, FontWeight.w800).copyWith(letterSpacing: -0.4),
      ),
      if (style.me.isNotEmpty)
        Text(
          style.l.pdfBetween(style.me, person.name),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.text(9, FontWeight.w500, _Style.muted),
        ),
      const SizedBox(height: 10),
    ],
  );
}

class _Tiles extends StatelessWidget {
  const _Tiles(this.person, this.section, this.style);

  final Person person;
  final StatementSection section;
  final _Style style;

  @override
  Widget build(BuildContext context) {
    final l = style.l;
    final closing = section.closing;
    final owed = closing.isNegative;
    Widget tile(String label, Money amount, {bool last = false}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: last
              ? (owed ? const Color(0xFFFBEDEB) : const Color(0xFFEEF7F2))
              : null,
          border: last
              ? null
              : BorderDirectional(end: BorderSide(color: _Style.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.text(8, FontWeight.w600, _Style.muted),
            ),
            const SizedBox(height: 3),
            Text(
              style.money(last ? amount.abs() : amount),
              maxLines: 1,
              textDirection: TextDirection.ltr,
              style: style.text(
                13,
                FontWeight.w800,
                last ? (owed ? _Style.danger : _Style.brand) : null,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: _Style.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!section.broughtForward.isZero)
            tile(l.pdfBroughtForward, section.broughtForward),
          tile(l.pdfGivenTo(person.name), section.given),
          tile(l.pdfReceivedFrom(person.name), section.received),
          tile(style.standing(person, closing), closing, last: true),
        ],
      ),
    );
  }
}

// Column widths; Details takes the rest.
const double _dateW = 64;
const double _amountW = 72;

class _TableHead extends StatelessWidget {
  const _TableHead(this.style);

  final _Style style;

  @override
  Widget build(BuildContext context) {
    final l = style.l;
    final s = style.text(7.5, FontWeight.w700, _Style.muted);
    Widget amount(String t) => SizedBox(
      width: _amountW,
      child: Text(t.toUpperCase(), textAlign: TextAlign.end, style: s),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _Style.ink, width: 1.2)),
      ),
      child: Padding(
        // Room for descenders above the rule.
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              width: _dateW,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 4),
                child: Text(l.date.toUpperCase(), style: s),
              ),
            ),
            Expanded(child: Text(l.pdfDetails.toUpperCase(), style: s)),
            amount(l.pdfGiven),
            amount(l.pdfReceived),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: amount(l.pdfBalance),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  _Row(LedgerLine line, this.style)
    : date = line.occurredAt,
      title = _title(line, style.l),
      detail = _detail(line),
      delta = line.delta,
      balance = line.runningBalance,
      muted = line.writeOff != null,
      shaded = false;

  _Row.forward(PersonStatement statement, StatementSection s, this.style)
    : date = statement.span(style.today)?.$1 ?? style.today,
      title = style.l.pdfBroughtForward,
      detail = '',
      delta = null,
      balance = s.broughtForward,
      muted = false,
      shaded = true;

  final _Style style;
  final DateTime date;
  final String title;
  final String detail;

  /// Null for brought forward (no movement).
  final Money? delta;
  final Money balance;
  final bool muted;
  final bool shaded;

  static String _title(LedgerLine line, AppLocalizations l) {
    if (line.writeOff case final w?) {
      return w.isForgiven ? l.forgiven : l.writtenOff;
    }
    final gave = line.delta.isPositive;
    // A transfer between people (DECISIONS #167).
    if (line.view?.pairedWith case final other?) {
      return gave ? l.paidByForMe(other) : l.paidForMe(other);
    }
    return gave ? l.pdfGiven : l.pdfReceived;
  }

  static String _detail(LedgerLine line) {
    final note = line.writeOff?.note ?? line.view?.entry.note ?? '';
    return [if (note.isNotEmpty) note, ?line.view?.accountName].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final color = muted ? _Style.muted : _Style.ink;
    Widget amount(String t, [Color? c]) => SizedBox(
      width: _amountW,
      child: Text(
        t,
        textAlign: TextAlign.end,
        textDirection: TextDirection.ltr,
        style: style.text(9.5, FontWeight.w600, c ?? color),
      ),
    );
    final d = delta;
    return Container(
      height: _rowH,
      decoration: BoxDecoration(
        color: shaded ? _Style.paper : null,
        border: Border(bottom: BorderSide(color: _Style.line, width: 0.8)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _dateW,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              // Long month names (Hindi, Nepali) shrink rather than clip.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  style.day(date),
                  style: style.text(8.5, FontWeight.w500, color),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style
                      .text(
                        9.5,
                        shaded ? FontWeight.w700 : FontWeight.w600,
                        color,
                      )
                      .copyWith(fontStyle: muted ? FontStyle.italic : null),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style.text(7.5, FontWeight.w500, _Style.muted),
                  ),
              ],
            ),
          ),
          amount(d != null && d.isPositive ? style.number(d) : ''),
          amount(
            d != null && d.isNegative ? style.number(d.abs()) : '',
            muted ? null : _Style.brand,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: amount(
              style.number(balance),
              balance.isNegative ? _Style.danger : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer(this.style, {required this.number, required this.total});

  final _Style style;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l = style.l;
    final small = style.text(7.5, FontWeight.w500, _Style.muted);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: _Style.line)),
      ),
      child: Row(
        children: [
          _Logo(style, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.pdfMadeWith, style: style.text(9, FontWeight.w700)),
                Text(l.pdfPitch, style: small),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(l.pdfScan, style: small),
              Text(l.pdfPage(number, total), style: small),
            ],
          ),
          const SizedBox(width: 8),
          SizedBox.square(
            dimension: 40,
            child: CustomPaint(painter: _QrPainter(style.qr, _Style.ink)),
          ),
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.qr, this.color);

  final QrImage qr;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final n = qr.moduleCount;
    final cell = size.width / n;
    final path = Path();
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (qr.isDark(y, x)) {
          path.addRect(Rect.fromLTWH(x * cell, y * cell, cell, cell));
        }
      }
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.qr != qr;
}
