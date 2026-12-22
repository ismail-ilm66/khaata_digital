import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/date_labels.dart';
import '../../../core/lifecycle/system_screens.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../domain/feedback.dart';

/// What users sent from Send feedback, for the team (DECISIONS #184):
/// sign in with Google; firestore.rules lets only the admins read. In
/// English only, as nobody else sees it.
class FeedbackInboxScreen extends StatefulWidget {
  const FeedbackInboxScreen({super.key});

  @override
  State<FeedbackInboxScreen> createState() => _FeedbackInboxScreenState();
}

class _FeedbackInboxScreenState extends State<FeedbackInboxScreen> {
  final _inbox = getIt<FeedbackInbox>();
  late Stream<List<FeedbackItem>>? _items = _watch();
  FeedbackKind? _kind;
  bool _hideDone = true;
  bool _busy = false;

  Stream<List<FeedbackItem>>? _watch() =>
      _inbox.signedInAs == null ? null : _inbox.watch();

  Future<void> _signIn() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await _inbox.signIn();
    } catch (e) {
      messenger.toast("Couldn't sign in: $e");
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _items = _watch();
        });
      }
    }
  }

  Future<void> _signOut() async {
    await _inbox.signOut();
    if (mounted) setState(() => _items = null);
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return PageScaffold(
      title: 'Feedback inbox',
      subtitle: _inbox.signedInAs,
      trailing: items == null
          ? null
          : HeaderButton(
              key: const Key('inboxSignOut'),
              icon: AppIcons.signOut,
              tooltip: 'Sign out',
              onPressed: _signOut,
            ),
      slivers: [
        if (items == null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: AppIcons.feedback,
              title: "For Kharcha's team",
              message:
                  'Sign in with a Google account that is allowed to read '
                  'feedback.',
              action: FilledButton(
                key: const Key('inboxSignIn'),
                onPressed: _busy ? null : _signIn,
                child: const Text('Sign in with Google'),
              ),
            ),
          )
        else
          StreamBuilder<List<FeedbackItem>>(
            stream: items,
            builder: (context, snap) {
              if (snap.error is NotAnAdmin) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: AppIcons.lock,
                    title: "This account can't read feedback",
                    message:
                        '${_inbox.signedInAs} isn\'t an admin. Sign out and '
                        'use another account.',
                    action: OutlinedButton(
                      onPressed: _signOut,
                      child: const Text('Sign out'),
                    ),
                  ),
                );
              }
              if (snap.hasError) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: AppIcons.warning,
                    message: '${snap.error}',
                  ),
                );
              }
              final all = snap.data;
              if (all == null) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return _List(
                all: all,
                kind: _kind,
                hideDone: _hideDone,
                onKind: (k) => setState(() => _kind = k),
                onHideDone: (v) => setState(() => _hideDone = v),
              );
            },
          ),
      ],
    );
  }
}

class _List extends StatelessWidget {
  const _List({
    required this.all,
    required this.kind,
    required this.hideDone,
    required this.onKind,
    required this.onHideDone,
  });

  final List<FeedbackItem> all;
  final FeedbackKind? kind;
  final bool hideDone;
  final ValueChanged<FeedbackKind?> onKind;
  final ValueChanged<bool> onHideDone;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final x in all)
        if ((kind == null || x.message.kind == kind) && !(hideDone && x.done))
          x,
    ];
    final open = all.where((x) => !x.done).length;
    Widget pill(FeedbackKind? k, String label) => PillButton(
      key: Key('inbox-${k?.name ?? 'all'}'),
      label: label,
      selected: kind == k,
      onTap: () => onKind(k),
    );
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      sliver: SliverList.list(
        children: [
          Text(
            '${all.length} messages · $open not done',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.m),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.s,
            children: [
              pill(null, 'All'),
              pill(FeedbackKind.idea, 'Ideas'),
              pill(FeedbackKind.problem, 'Problems'),
              pill(FeedbackKind.other, 'Other'),
              PillButton(
                key: const Key('inboxHideDone'),
                icon: AppIcons.check,
                label: 'Hide done',
                selected: hideDone,
                onTap: () => onHideDone(!hideDone),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          if (shown.isEmpty)
            const EmptyState(icon: AppIcons.feedback, message: 'Nothing here.')
          else
            for (final x in shown) ...[
              _Message(x),
              const SizedBox(height: AppSpacing.m),
            ],
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.item);

  final FeedbackItem item;

  static IconData _icon(FeedbackKind k) => switch (k) {
    FeedbackKind.idea => AppIcons.idea,
    FeedbackKind.problem => AppIcons.bug,
    FeedbackKind.other => AppIcons.chat,
  };

  /// Email opens a reply; anything else is taken as a WhatsApp number
  /// (a Pakistani 03… number gets +92).
  Future<void> _reply(BuildContext context) async {
    final m = item.message;
    final contact = m.contact.trim();
    final Uri uri;
    if (contact.contains('@')) {
      uri = Uri(
        scheme: 'mailto',
        path: contact,
        query: 'subject=${Uri.encodeComponent('Re: your Kharcha feedback')}',
      );
    } else {
      var digits = contact.replaceAll(RegExp(r'\D'), '');
      if (digits.startsWith('00')) digits = digits.substring(2);
      if (digits.startsWith('0') && m.country == 'PK') {
        digits = '92${digits.substring(1)}';
      }
      uri = Uri.parse('https://wa.me/$digits');
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      final opened = await SystemScreens.show(
        () => launchUrl(uri, mode: LaunchMode.externalApplication),
      );
      if (opened) return;
    } catch (_) {
      // Fall through to copying.
    }
    await Clipboard.setData(ClipboardData(text: contact));
    messenger.toast('Copied $contact');
  }

  Future<void> _delete(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this message?'),
        content: const Text("It can't be brought back."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure == true) await getIt<FeedbackInbox>().delete(item.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = item.message;
    final at = item.createdAt;
    return Opacity(
      opacity: item.done ? 0.6 : 1,
      child: SurfaceCard(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TintedBadge(
                    icon: _icon(m.kind),
                    color: m.kind == FeedbackKind.problem ? c.danger : c.brand,
                    size: 32,
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: Text(
                      at == null ? 'Just now' : context.dateTimeLabel(at),
                      style: context.text.bodySmall,
                    ),
                  ),
                  if (item.done) Icon(AppIcons.check, size: 18, color: c.brand),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              SelectableText(m.text, style: context.text.bodyLarge),
              if (m.contact.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.m),
                PillButton(
                  key: Key('reply-${item.id}'),
                  icon: m.contact.contains('@') ? AppIcons.note : AppIcons.chat,
                  label: m.contact,
                  onTap: () => _reply(context),
                ),
              ],
              const SizedBox(height: AppSpacing.m),
              Text(
                [
                  m.appVersion,
                  m.system,
                  m.language,
                  m.country,
                ].where((s) => s.isNotEmpty).join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall,
              ),
              Row(
                children: [
                  TextButton(
                    key: Key('done-${item.id}'),
                    onPressed: () => getIt<FeedbackInbox>().setDone(
                      item.id,
                      done: !item.done,
                    ),
                    child: Text(item.done ? 'Not done' : 'Mark done'),
                  ),
                  const Spacer(),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: c.danger),
                    onPressed: () => _delete(context),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
