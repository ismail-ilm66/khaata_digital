import 'package:flutter/material.dart';

import '../di/injection.dart';
import '../theme/app_tokens.dart';
import '../theme/context_x.dart';
import '../widgets/app_icons.dart';
import '../widgets/tinted_badge.dart';
import 'app_update.dart';

/// Covers the whole app with "Update Kharcha" once the update check says
/// this build is retired (DECISIONS #154). It checks after the first
/// frame and again on resume, so start-up never waits for the network,
/// and opens Google Play's update straight away.
class UpdateGate extends StatefulWidget {
  const UpdateGate({super.key, required this.child});

  final Widget child;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  bool _blocked = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Once blocked, it stays blocked for this run, even if a later check
  /// can't reach the network.
  Future<void> _check() async {
    if (_blocked || _checking) return;
    _checking = true;
    final update = getIt<AppUpdate>();
    try {
      if (!await update.required() || !mounted) return;
    } finally {
      _checking = false;
    }
    setState(() => _blocked = true);
    await update.start();
  }

  /// A launch and a resume can ask at once; one check at a time.
  bool _checking = false;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (_blocked) const Positioned.fill(child: _UpdateScreen()),
    ],
  );
}

class _UpdateScreen extends StatelessWidget {
  const _UpdateScreen();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Material(
      key: const Key('updateGate'),
      color: c.paper,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              const Spacer(),
              const TintedBadge(icon: AppIcons.download, size: 72),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l.updateTitle,
                textAlign: TextAlign.center,
                style: context.text.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                l.updateBody,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge!.copyWith(color: c.inkMuted),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('updateNow'),
                  onPressed: () => getIt<AppUpdate>().start(),
                  child: Text(l.updateNow),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
