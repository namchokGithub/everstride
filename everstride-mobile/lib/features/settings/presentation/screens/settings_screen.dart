import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/cozy_header.dart';
import '../../../../app/ui/cozy_panel.dart';
import '../../../../app/ui/game_art.dart';
import '../../../../app/ui/scene_scaffold.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/format_number.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/controllers/player_cloud_sync_controller.dart';
import '../../../health/presentation/controllers/health_availability_controller.dart';
import '../../../health/presentation/controllers/health_permission_controller.dart';
import '../../../health/presentation/controllers/health_sync_controller.dart';
import '../../../health/presentation/widgets/debug_steps_seeder.dart';
import '../controllers/display_settings_controller.dart';
import '../widgets/display_settings_dialogs.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availability = ref.watch(healthConnectAvailabilityProvider);
    final availabilityText = switch (availability) {
      AsyncData(value: Ok(value: true)) => 'Connected',
      AsyncData(value: Ok(value: false)) => 'Not available',
      AsyncData(value: Err()) => 'Error',
      AsyncError() => 'Error',
      _ => 'Checking...',
    };
    final permission = ref.watch(healthPermissionControllerProvider);
    final permissionText = switch (permission) {
      null => 'Checking...',
      AsyncData(value: Ok(value: true)) => 'Granted',
      AsyncData(value: Ok(value: false)) => 'Denied',
      AsyncData(value: Err()) => 'Error',
      AsyncError() => 'Error',
      _ => 'Requesting...',
    };
    final sync = ref.watch(healthSyncControllerProvider);
    final syncing = sync?.isLoading ?? false;
    final auth = ref.watch(authControllerProvider);
    final authAvailable = ref.watch(authRepositoryProvider).isAvailable;
    final backup = ref.watch(playerCloudSyncControllerProvider);

    final display = ref.watch(displaySettingsProvider);
    final colors = CozyColors.of(context);

    return CozyScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CozyHeader(title: 'Settings', onBack: () => context.pop()),
            const SizedBox(height: 16),
            _ProfileCard(name: auth?.email ?? 'Guest'),
            if (auth != null &&
                backup.state == CloudBackupState.confirmationRequired) ...[
              const SizedBox(height: 16),
              _BackupNotice(
                title: 'Cloud backup found',
                message: 'Choose whether to restore it or replace it with this device.',
                action: 'Review',
                onPressed: () => _chooseCloudBackup(context, ref),
              ),
            ] else if (auth != null &&
                backup.state == CloudBackupState.failed) ...[
              const SizedBox(height: 16),
              _BackupNotice(
                title: 'Backup failed',
                message: backup.message ?? 'Try again when online.',
                action: 'Retry',
                onPressed: () => ref
                    .read(playerCloudSyncControllerProvider.notifier)
                    .retry(),
              ),
            ],
            const SizedBox(height: 16),
            CozyPanel(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.person_outline,
                      label: 'Account',
                      detail: !authAvailable
                          ? 'Cloud Backup unavailable'
                          : auth == null
                          ? 'Sign in to back up your progress'
                          : _backupText(backup),
                      onTap: authAvailable && auth == null
                          ? () => context.push('/auth')
                          : null,
                    ),
                    Divider(height: 1, color: colors.track),
                    _SettingsRow(
                      icon: Icons.track_changes,
                      label: 'Goals',
                      detail:
                          '${formatThousands(display.dailyStepGoal)} steps a day',
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => const StepGoalDialog(),
                      ),
                    ),
                    Divider(height: 1, color: colors.track),
                    _SettingsRow(
                      icon: Icons.sync,
                      label: 'Data & Sync',
                      detail:
                          'Health Connect: $availabilityText\nPermission: $permissionText',
                      busy: syncing,
                      onTap: syncing
                          ? null
                          : () => ref
                                .read(healthSyncControllerProvider.notifier)
                                .sync(),
                    ),
                    Divider(height: 1, color: colors.track),
                    _SettingsRow(
                      icon: Icons.palette_outlined,
                      label: 'Appearance',
                      detail: themeModeLabel(display.themeMode),
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => const AppearanceDialog(),
                      ),
                    ),
                    Divider(height: 1, color: colors.track),
                    const _SettingsRow(
                      icon: Icons.info_outline,
                      label: 'About',
                      detail: 'Everstride MVP build',
                    ),
                  ],
                ),
              ),
            ),
            if (auth != null) ...[
              const SizedBox(height: 16),
              CozyButton(
                label: 'Sign Out',
                variant: CozyButtonVariant.danger,
                minHeight: 56,
                leading: Icon(Icons.logout, color: colors.danger),
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
            if (kDebugMode) ...[
              const SizedBox(height: 32),
              Text(
                'Debug Tools',
                style: CozyText.section.copyWith(color: colors.ink),
              ),
              const SizedBox(height: 12),
              const DebugStepsSeeder(),
            ],
          ],
        ),
      ),
    );
  }

  static String _backupText(CloudBackupStatus status) => switch (status.state) {
    CloudBackupState.idle => 'Signed in · Backup ready',
    CloudBackupState.syncing => 'Cloud Backup syncing…',
    CloudBackupState.backedUp => 'Cloud Backup up to date',
    CloudBackupState.failed => 'Cloud Backup needs attention',
    CloudBackupState.confirmationRequired => 'Backup confirmation required',
    CloudBackupState.unavailable => 'Cloud Backup unavailable',
  };

  static Future<void> _chooseCloudBackup(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final choice = await showDialog<_CloudBackupChoice>(
      context: context,
      builder: (context) {
        final colors = CozyColors.of(context);
        return AlertDialog(
          scrollable: true,
          title: Text(
            'Choose cloud backup',
            style: CozyText.title.copyWith(color: colors.ink),
          ),
          // The buttons are part of the content so that they scroll with it.
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Restore cloud backup replaces progress on this device. Replace '
                'cloud backup permanently overwrites the signed-in account backup '
                'with this device. Restore is the safer choice.',
                style: CozyText.body.copyWith(color: colors.ink),
              ),
              const SizedBox(height: 20),
              CozyButton(
                label: 'Restore cloud backup',
                minHeight: 56,
                onPressed: () =>
                    Navigator.pop(context, _CloudBackupChoice.restore),
              ),
              const SizedBox(height: 12),
              CozyButton(
                label: 'Replace cloud backup',
                variant: CozyButtonVariant.danger,
                minHeight: 56,
                onPressed: () =>
                    Navigator.pop(context, _CloudBackupChoice.replace),
              ),
              const SizedBox(height: 12),
              CozyButton(
                label: 'Cancel',
                variant: CozyButtonVariant.secondary,
                minHeight: 56,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
    switch (choice) {
      case _CloudBackupChoice.restore:
        await ref
            .read(playerCloudSyncControllerProvider.notifier)
            .restoreCloudBackup();
        return;
      case _CloudBackupChoice.replace:
        await ref
            .read(playerCloudSyncControllerProvider.notifier)
            .confirmOverwrite();
        return;
      case null:
        return;
    }
  }
}

enum _CloudBackupChoice { restore, replace }

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    return Semantics(
      button: true,
      child: CozyPanel(
        padding: EdgeInsets.zero,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => context.push('/character'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.panelBorder, width: 2),
                    ),
                    child: const ClipOval(child: ArtImage(GameArt.avatar)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: CozyText.section.copyWith(color: colors.ink),
                        ),
                        Text(
                          'View Profile',
                          style: CozyText.supporting.copyWith(
                            color: colors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: colors.ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.detail,
    this.busy = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String detail;
  final bool busy;

  /// Null for a row that only shows information.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    return ListTile(
      minTileHeight: 62,
      leading: Icon(icon, color: colors.ink),
      title: Text(label, style: CozyText.body.copyWith(color: colors.ink)),
      subtitle: Text(
        detail,
        style: CozyText.supporting.copyWith(color: colors.inkMuted),
      ),
      trailing: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : onTap == null
          ? null
          : Icon(Icons.chevron_right, color: colors.ink),
      onTap: onTap,
    );
  }
}

class _BackupNotice extends StatelessWidget {
  const _BackupNotice({
    required this.title,
    required this.message,
    required this.action,
    required this.onPressed,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    return CozyPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: CozyText.section.copyWith(color: colors.ink)),
          const SizedBox(height: 4),
          Text(message, style: CozyText.body.copyWith(color: colors.ink)),
          const SizedBox(height: 12),
          CozyButton(label: action, minHeight: 56, onPressed: onPressed),
        ],
      ),
    );
  }
}
