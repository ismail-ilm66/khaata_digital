import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/di/injection.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/lifecycle/system_screens.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../../settings/presentation/country_picker.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../../transactions/data/receipt_store.dart';
import '../domain/account_logos.dart';
import '../domain/account_presets.dart';
import '../domain/account_type.dart';
import 'account_badge.dart';

/// The bank or wallet an account's name refers to, never Cash (#203).
AccountPreset? presetFromName(String name) {
  final p = AccountPresets.match(name);
  return p == null || p.key == AccountPresets.cash.key ? null : p;
}

/// What an account's icon is, in words: the Logo row's subtitle (#203).
String logoDescription(BuildContext context, String? iconKey, String name) {
  final l = context.l10n;
  if (iconKey == AccountLogos.none) return l.logoNone;
  if (AccountLogos.photoOf(iconKey) != null) return l.logoPhoto;
  if (AccountPresets.byKey(iconKey) case final p?) return p.name;
  final found = presetFromName(name);
  return found == null ? l.logoNoneFound : l.logoFromNameFound(found.name);
}

/// The Logo row's list (#203): from the name, no logo, the user's own
/// picture, then the country's banks and wallets, then everyone else's.
/// Returns the new icon key, wrapped so "from the name" (null) differs
/// from cancelling (null result).
Future<({String? key})?> pickLogo(
  BuildContext context, {
  required String? current,
  required String name,
  required AccountType type,
  int? color,
}) async {
  final l = context.l10n;
  final country = context.read<CountryCubit>().state;
  final here = [
    for (final p in AccountPresets.forCountry(country.code))
      if (p.key != AccountPresets.cash.key) p,
  ];
  final hereKeys = {for (final p in here) p.key};
  final elsewhere = [
    for (final p in AccountPresets.all)
      if (p.key != AccountPresets.cash.key && !hereKeys.contains(p.key)) p,
  ];
  final found = presetFromName(name);
  final ownPhoto = AccountLogos.photoOf(current) != null;
  const auto = '', photo = '\u0000photo';
  Widget badge(String? key) =>
      AccountBadge(type: type, iconKey: key, color: color, size: 36);
  PickItem<String> preset(AccountPreset p, String group) => PickItem(
    value: p.key,
    title: p.name,
    subtitle: context.accountTypeName(p.type),
    leading: badge(p.key),
    group: group,
  );

  final picked = await pickOne<String>(
    context,
    title: l.logo,
    selected: current == null ? auto : (ownPhoto ? photo : current),
    searchable: true,
    items: [
      PickItem(
        value: auto,
        title: l.logoFromName,
        subtitle: found?.name ?? l.logoNoneFound,
        leading: badge(found?.key),
        pinned: true,
      ),
      PickItem(
        value: AccountLogos.none,
        title: l.logoNone,
        leading: badge(AccountLogos.none),
        pinned: true,
      ),
      PickItem(
        value: photo,
        title: l.logoChoosePhoto,
        subtitle: ownPhoto ? l.logoPhoto : null,
        leading: ownPhoto
            ? badge(current)
            : TintedBadge(
                icon: AppIcons.gallery,
                color: context.colors.brand,
                size: 36,
              ),
        pinned: true,
      ),
      for (final p in here) preset(p, countryName(context, country)),
      for (final p in elsewhere) preset(p, l.logoOtherCountries),
    ],
  );
  if (picked == null || !context.mounted) return null;
  if (picked == auto) return (key: null);
  if (picked != photo) return (key: picked);
  return _choosePhoto(context);
}

/// The user's own picture from the gallery, small and square-ish, kept
/// with the receipts so backups carry it.
Future<({String? key})?> _choosePhoto(BuildContext context) async {
  final failed = context.l10n.logoPhotoFailed;
  final file = await SystemScreens.show(
    () => ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 90,
    ),
  );
  if (file == null) return null;
  try {
    final stored = await getIt<ReceiptStore>().store(file.path);
    return (key: AccountLogos.photoKey(stored.fileName));
  } catch (_) {
    if (context.mounted) showToast(context, failed);
    return null;
  }
}
