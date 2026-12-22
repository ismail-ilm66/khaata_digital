import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:qr/qr.dart';

import '../../features/rating/data/rating_prompt.dart';
import '../l10n/gen/app_localizations.dart';
import '../money/money.dart';
import '../money/money_format.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'image_pdf.dart';

/// A statement as the shared PDF shows it (DECISIONS #178): a person's
/// hisab or an account's. One or more [parts] (a person's currencies),
/// each starting on a new page.
@immutable
class StatementDocument {
  const StatementDocument({
    required this.heading,
    required this.period,
    required this.firstColumn,
    required this.secondColumn,
    required this.parts,
    this.greenFirst = false,
  });

  /// "STATEMENT" / "ACCOUNT STATEMENT", top right.
  final String heading;

  /// "1 Oct 2026 – 20 Dec 2026".
  final String period;

  /// The two money columns: Given / Received, In / Out.
  final String firstColumn;
  final String secondColumn;

  /// Which money column is the good news, in green: money in for an
  /// account (first), money received back for a person (second).
  final bool greenFirst;
  final List<StatementPart> parts;
}

@immutable
class StatementPart {
  const StatementPart({
    required this.name,
    required this.tiles,
    required this.lines,
    this.subtitle,
    this.notes = const [],
    this.opening,
  });

  /// The person or account, large.
  final String name;
  final String? subtitle;

  /// Totals; the last one is the balance, tinted.
  final List<StatementTile> tiles;

  /// Small lines under the totals ("Written off Rs 300").
  final List<String> notes;

  /// The shaded first line (brought forward, opening balance).
  final StatementLine? opening;

  /// Oldest first.
  final List<StatementLine> lines;
}

@immutable
class StatementTile {
  const StatementTile(this.label, this.amount, {this.negative = false});

  final String label;

  /// As shown (already made positive where the label says which way).
  final Money amount;

  /// The balance tile in red: you owe, or the account is below zero.
  final bool negative;
}

@immutable
class StatementLine {
  const StatementLine({
    required this.date,
    required this.title,
    required this.balance,
    this.detail = '',
    this.first,
    this.second,
    this.muted = false,
  });

  final DateTime date;
  final String title;
  final String detail;

  /// The amount in the first / second money column, if any (positive).
  final Money? first;
  final Money? second;

  /// The balance after this line.
  final Money balance;

  /// Italic and grey: a write-off, which moved no money.
  final bool muted;
}

/// "20 Dec 2026" in the statement's language.
String statementDay(DateTime d, String locale) =>
    DateFormat('d MMM y', locale).format(d.toLocal());

/// [doc] as an A4 PDF: Kharcha's mark, the totals, then every line with
/// the balance after it; "Made with Kharcha" and a QR code to the Play
/// listing on every page.
Future<Uint8List> statementPdf(
  StatementDocument doc, {
  required AppLocalizations l,
  required ui.FlutterView view,
  required String title,
  DateTime? now,
}) async {
  final style = _Style(
    l: l,
    locale: l.localeName,
    today: now ?? DateTime.now(),
    logo: await _logo(),
    qr: QrImage(
      QrCode.fromData(
        data: playListingUrl,
        errorCorrectLevel: QrErrorCorrectLevel.M,
      ),
    ),
  );
  final specs = paginate(doc);
  return imagePdf(
    [
      for (final (i, spec) in specs.indexed)
        _Page(
          doc: doc,
          spec: spec,
          style: style,
          number: i + 1,
          total: specs.length,
        ),
    ],
    view: view,
    title: title,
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

/// One page: a part's first page carries the name and totals, later
/// pages a short header. [lines] index into the part's lines; the
/// opening line (when there is one) leads the part's first page.
class StatementPageSpec {
  const StatementPageSpec(this.part, this.first, this.lines);

  final int part;
  final bool first;
  final List<int> lines;
}

/// Splits [doc] into pages: each part starts a new page.
List<StatementPageSpec> paginate(StatementDocument doc) {
  final pages = <StatementPageSpec>[];
  for (final (i, part) in doc.parts.indexed) {
    final firstFixed =
        _headerH +
        _partyH +
        _tilesH +
        (part.notes.isEmpty ? 0 : _notesH) +
        _gapH +
        _tableHeadH;
    const laterFixed = _headerH + _gapH + _tableHeadH;
    var first = ((_bodyH - firstFixed) / _rowH).floor();
    if (part.opening != null) first--;
    final later = ((_bodyH - laterFixed) / _rowH).floor();
    var next = 0;
    var isFirst = true;
    do {
      final end = (next + (isFirst ? first : later)).clamp(
        0,
        part.lines.length,
      );
      pages.add(
        StatementPageSpec(i, isFirst, [for (var r = next; r < end; r++) r]),
      );
      next = end;
      isFirst = false;
    } while (next < part.lines.length);
  }
  return pages;
}

class _Style {
  _Style({
    required this.l,
    required this.locale,
    required this.today,
    required this.logo,
    required this.qr,
  });

  final AppLocalizations l;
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

  String day(DateTime d) => statementDay(d, locale);

  /// "Rs 3,000"; negative with a minus.
  String money(Money m) => const MoneyFormat().format(m);

  /// The bare number for table columns.
  String number(Money m) {
    final p = const MoneyFormat().parts(m);
    return '${p.sign}${p.number}';
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.doc,
    required this.spec,
    required this.style,
    required this.number,
    required this.total,
  });

  final StatementDocument doc;
  final StatementPageSpec spec;
  final _Style style;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final part = doc.parts[spec.part];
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
                        child: _Header(
                          doc,
                          style,
                          compactName: spec.first ? null : part.name,
                        ),
                      ),
                      if (spec.first) ...[
                        SizedBox(height: _partyH, child: _Party(part, style)),
                        SizedBox(
                          height: _tilesH,
                          child: _Tiles(part.tiles, style),
                        ),
                        if (part.notes.isNotEmpty)
                          SizedBox(
                            height: _notesH,
                            child: Align(
                              alignment: AlignmentDirectional.bottomStart,
                              child: Text(
                                part.notes.join('  ·  '),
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
                      SizedBox(
                        height: _tableHeadH,
                        child: _TableHead(doc, style),
                      ),
                      if (spec.first && part.opening != null)
                        _Row(part.opening!, style, shaded: true),
                      for (final r in spec.lines)
                        _Row(part.lines[r], style, greenFirst: doc.greenFirst),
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
  const _Header(this.doc, this.style, {required this.compactName});

  final StatementDocument doc;
  final _Style style;

  /// On later pages, the name beside the mark.
  final String? compactName;

  @override
  Widget build(BuildContext context) {
    final muted = style.text(8.5, FontWeight.w500, _Style.muted);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Logo(style, size: 22),
        const SizedBox(width: 7),
        Text('Kharcha', style: style.text(15, FontWeight.w800)),
        if (compactName case final name?) ...[
          const SizedBox(width: 14),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                name,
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
              doc.heading.toUpperCase(),
              style: style
                  .text(10, FontWeight.w800)
                  .copyWith(letterSpacing: 0.8),
            ),
            const SizedBox(height: 2),
            Text(doc.period, style: muted),
            Text(style.l.pdfMadeOn(style.day(style.today)), style: muted),
          ],
        ),
      ],
    );
  }
}

class _Party extends StatelessWidget {
  const _Party(this.part, this.style);

  final StatementPart part;
  final _Style style;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text(
        part.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.text(22, FontWeight.w800).copyWith(letterSpacing: -0.4),
      ),
      if (part.subtitle case final subtitle?)
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.text(9, FontWeight.w500, _Style.muted),
        ),
      const SizedBox(height: 10),
    ],
  );
}

class _Tiles extends StatelessWidget {
  const _Tiles(this.tiles, this.style);

  final List<StatementTile> tiles;
  final _Style style;

  @override
  Widget build(BuildContext context) {
    Widget tile(StatementTile t, {required bool last}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: last
              ? (t.negative ? const Color(0xFFFBEDEB) : const Color(0xFFEEF7F2))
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
              t.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.text(8, FontWeight.w600, _Style.muted),
            ),
            const SizedBox(height: 3),
            Text(
              style.money(t.amount),
              maxLines: 1,
              textDirection: TextDirection.ltr,
              style: style.text(
                13,
                FontWeight.w800,
                last ? (t.negative ? _Style.danger : _Style.brand) : null,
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
          for (final (i, t) in tiles.indexed)
            tile(t, last: i == tiles.length - 1),
        ],
      ),
    );
  }
}

// Column widths; Details takes the rest.
const double _dateW = 64;
const double _amountW = 72;

class _TableHead extends StatelessWidget {
  const _TableHead(this.doc, this.style);

  final StatementDocument doc;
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
            amount(doc.firstColumn),
            amount(doc.secondColumn),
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
  const _Row(
    this.line,
    this.style, {
    this.shaded = false,
    this.greenFirst = false,
  });

  final StatementLine line;
  final _Style style;
  final bool shaded;
  final bool greenFirst;

  @override
  Widget build(BuildContext context) {
    final color = line.muted ? _Style.muted : _Style.ink;
    Widget amount(String t, [Color? c]) => SizedBox(
      width: _amountW,
      child: Text(
        t,
        textAlign: TextAlign.end,
        textDirection: TextDirection.ltr,
        style: style.text(9.5, FontWeight.w600, c ?? color),
      ),
    );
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
                  style.day(line.date),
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
                  line.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style
                      .text(
                        9.5,
                        shaded ? FontWeight.w700 : FontWeight.w600,
                        color,
                      )
                      .copyWith(
                        fontStyle: line.muted ? FontStyle.italic : null,
                      ),
                ),
                if (line.detail.isNotEmpty)
                  Text(
                    line.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style.text(7.5, FontWeight.w500, _Style.muted),
                  ),
              ],
            ),
          ),
          amount(
            line.first == null ? '' : style.number(line.first!),
            greenFirst && !line.muted ? _Style.brand : null,
          ),
          amount(
            line.second == null ? '' : style.number(line.second!),
            !greenFirst && !line.muted ? _Style.brand : null,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: amount(
              style.number(line.balance),
              line.balance.isNegative ? _Style.danger : null,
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
