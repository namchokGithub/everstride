import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/controllers/player_cloud_sync_controller.dart';

/// Wraps Camp and every screen opened from it. Watching Cloud Backup here keeps
/// it running on all of them, without any single screen owning it.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(playerCloudSyncControllerProvider);
    return child;
  }
}
