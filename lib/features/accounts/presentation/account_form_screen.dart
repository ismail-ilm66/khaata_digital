import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/money/currency.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../domain/account.dart';
import '../domain/account_presets.dart';
import '../domain/account_type.dart';
import 'account_badge.dart';
import 'account_form_cubit.dart';
import 'logo_picker.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/feedback/haptics.dart';
import '../../../core/router/routes.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/telemetry/usage_profile.dart';

/// Route argument: edit [account], or create (optionally from [preset]).
@immutable
class AccountFormArgs {
  const AccountFormArgs({this.account, this.preset});

  final Account? account;
  final AccountPreset? preset;
}

class AccountFormScreen extends StatelessWidget {
  const AccountFormScreen({super.key, required this.args});

  final AccountFormArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<AccountFormCubit>();
        if (args.account case final a?) {
          cubit.startEdit(a);
        } else {
          cubit.startNew(
            preset: args.preset,
            currency: getIt<CurrencyCubit>().state,
          );
        }
        return cubit;
      },
      child: const _AccountForm(),
    );
  }
}

class _AccountForm extends StatefulWidget {
  const _AccountForm();

  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  final _formKey = GlobalKey<FormState>();
  late final AccountFormCubit _cubit = context.read<AccountFormCubit>();
  late final _name = TextEditingController(text: _cubit.state.draft.name);
  late final _opening = TextEditingController(
    text: _cubit.state.draft.openingBalance.isZero
        ? ''
        : AmountField.textOf(_cubit.state.draft.openingBalance),
  );

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final d = _cubit.state.draft;
    _cubit
      ..update(
        d.copyWith(
          name: _name.text,
          openingBalance: AmountField.read(_opening, d.currency),
        ),
      )
      ..save();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<AccountFormCubit, AccountFormState>(
      listenWhen: (a, b) =>
          a.status != b.status || a.duplicateName != b.duplicateName,
      listener: (context, s) {
        if (s.status
            case AccountFormStatus.saved || AccountFormStatus.archived) {
          unawaited(Haptics.success());
          if (s.status == AccountFormStatus.saved && !s.isEditing) {
            getIt<Telemetry>().event('account_added', {
              'type': s.draft.type.name,
              'currency': s.draft.currency.code,
            });
            getIt<UsageProfile>().checkSoon();
          }
          // The account's page closes too when it was archived.
          Navigator.pop(context, s.status);
          showToast(
            context,
            s.status == AccountFormStatus.archived
                ? l.accountArchived
                : l.saved,
          );
        }
        if (s.duplicateName) _formKey.currentState!.validate();
      },
      builder: (context, s) {
        final d = s.draft;
        return PageScaffold(
          title: s.isEditing ? l.editAccount : l.newAccount,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              sliver: SliverToBoxAdapter(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SurfaceCard(
                        children: [
                          Row(
                            children: [
                              // What it will show, as the name is typed.
                              ValueListenableBuilder(
                                valueListenable: _name,
                                builder: (context, name, _) => AccountBadge(
                                  key: const Key('accountFormBadge'),
                                  type: d.type,
                                  iconKey:
                                      d.iconKey ??
                                      presetFromName(name.text)?.key,
                                  color: d.color,
                                  size: 48,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.m),
                              Expanded(
                                child: TextFormField(
                                  key: const Key('accountName'),
                                  controller: _name,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                    labelText: l.accountName,
                                  ),
                                  onChanged: (_) {
                                    if (s.duplicateName) _cubit.update(d);
                                  },
                                  validator: (v) {
                                    if ((v ?? '').trim().isEmpty) {
                                      return l.nameRequired;
                                    }
                                    if (s.duplicateName) {
                                      return l.duplicateAccountName(v!.trim());
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          AmountField(
                            key: const Key('openingBalance'),
                            controller: _opening,
                            currency: d.currency,
                            label: l.openingBalance,
                            invalidMessage: l.invalidAmount,
                            allowNegative: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Section(
                        title: l.accountType,
                        child: Wrap(
                          spacing: AppSpacing.s,
                          runSpacing: AppSpacing.s,
                          children: [
                            for (final t in AccountType.values)
                              PillButton(
                                label: context.accountTypeName(t),
                                selected: d.type == t,
                                onTap: () => _cubit.update(d.copyWith(type: t)),
                              ),
                          ],
                        ),
                      ),
                      SurfaceCard(
                        children: [
                          SettingTile(
                            icon: AppIcons.accounts.filled,
                            title: l.currency,
                            trailing: Text(
                              d.currency.code,
                              style: context.text.titleSmall,
                            ),
                            onTap: () async {
                              final picked = await pickOne<Currency>(
                                context,
                                title: l.currency,
                                selected: d.currency,
                                items: [
                                  for (final c in Currency.known)
                                    PickItem(
                                      value: c,
                                      title: c.code,
                                      subtitle: c.symbol,
                                    ),
                                ],
                              );
                              if (picked != null) {
                                _cubit.update(d.copyWith(currency: picked));
                              }
                            },
                          ),
                          ValueListenableBuilder(
                            valueListenable: _name,
                            builder: (context, name, _) => SettingTile(
                              key: const Key('accountLogo'),
                              leading: AccountBadge(
                                type: d.type,
                                iconKey:
                                    d.iconKey ?? presetFromName(name.text)?.key,
                                color: d.color,
                                size: 32,
                              ),
                              title: l.logo,
                              subtitle: logoDescription(
                                context,
                                d.iconKey,
                                name.text,
                              ),
                              onTap: () async {
                                final picked = await pickLogo(
                                  context,
                                  current: d.iconKey,
                                  name: name.text,
                                  type: d.type,
                                  color: d.color,
                                );
                                if (picked != null) {
                                  _cubit.update(
                                    _cubit.state.draft.copyWith(
                                      iconKey: () => picked.key,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          SettingTile(
                            icon: AppIcons.hide,
                            title: l.excludeFromTotal,
                            subtitle: l.excludeFromTotalHint,
                            trailing: AppSwitch(
                              key: const Key('excludeSwitch'),
                              value: d.excludeFromTotal,
                              onChanged: (v) => _cubit.update(
                                d.copyWith(excludeFromTotal: v),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      FilledButton(
                        key: const Key('saveAccount'),
                        onPressed: s.status == AccountFormStatus.saving
                            ? null
                            : _save,
                        child: Text(l.save),
                      ),
                      if (s.isEditing) ...[
                        const SizedBox(height: AppSpacing.s),
                        TextButton.icon(
                          key: const Key('archiveAccount'),
                          onPressed: _cubit.archive,
                          icon: const Icon(AppIcons.archive, size: 18),
                          label: Text(l.archive),
                        ),
                        // Kept as an account by an import, but really
                        // someone you lend to (DECISIONS #168).
                        TextButton.icon(
                          key: const Key('toPersonLink'),
                          onPressed: () =>
                              context.push(Routes.toPerson(s.editingId!)),
                          icon: Icon(AppIcons.people.regular, size: 18),
                          label: Text(l.toPersonLink),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
