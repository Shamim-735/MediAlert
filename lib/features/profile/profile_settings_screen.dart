import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/language_switch_pill.dart';
import '../../core/widgets/medifolder_app_bar.dart';
import '../../state/app_controller.dart';

/// Screen 11 – Profile & Settings: Personal medical info, English/Bangla language switch,
/// Biometric App Lock, Encrypted Cloud Backup & Restore, and About / Creator credit.
class ProfileSettingsScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;

  const ProfileSettingsScreen({
    super.key,
    required this.onOpenDrawer,
  });

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _bloodCtrl = TextEditingController();
  final _allergyCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();
  bool _loaded = false;
  bool _backingUp = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = AppScope.of(context).currentUser;
    if (!_loaded && user != null) {
      _bloodCtrl.text = user.bloodGroup ?? '';
      _allergyCtrl.text = user.allergies ?? '';
      _emergencyCtrl.text = user.emergencyContact ?? '';
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _bloodCtrl.dispose();
    _allergyCtrl.dispose();
    _emergencyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);
    final user = controller.currentUser;
    if (user == null) return const SizedBox.shrink();

    final lastBackup = controller.backupHistory.isNotEmpty
        ? controller.backupHistory.first
        : null;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          MediFolderAppBar(
            userName: user.fullName,
            onMenuTap: widget.onOpenDrawer,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.pillMintBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.translate_rounded,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.t('language'),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                l10n.isBangla ? 'বাংলা (Bangla)' : 'English',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const LanguageSwitchPill(),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.t('personal_info'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${user.fullName} • ${user.email}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _bloodCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.t('blood_group'),
                          hintText: 'e.g., O+',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _allergyCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.t('allergies'),
                          hintText: 'e.g., Penicillin, Dust',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _emergencyCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.t('emergency_contact'),
                          hintText: 'Name & phone number',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ElevatedButton(
                        onPressed: () async {
                          await controller.updateProfile(
                            user.copyWith(
                              bloodGroup: _bloodCtrl.text.trim(),
                              allergies: _allergyCtrl.text.trim(),
                              emergencyContact: _emergencyCtrl.text.trim(),
                            ),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.t('save_profile'))),
                            );
                          }
                        },
                        child: Text(l10n.t('save_profile')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('security_privacy'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.primaryGreen,
                        title: Text(l10n.t('biometric_lock')),
                        subtitle: Text(l10n.t('biometric_subtitle')),
                        value: user.biometricEnabled,
                        onChanged: (val) async {
                          if (kIsWeb) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.t('biometric_web_notice')),
                              ),
                            );
                            return;
                          }
                          if (val) {
                            final ok =
                                await controller.biometricService.authenticate(
                              reason: l10n.t('unlock_biometrics'),
                            );
                            if (!ok) return;
                          }
                          await controller.updateProfile(
                            user.copyWith(biometricEnabled: val),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.t('cloud_backup'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lastBackup != null
                            ? '${l10n.t('last_backup')}: ${DateFormatters.dateTimeShort(lastBackup.timestamp)} (${lastBackup.recordCount})'
                            : l10n.t('never_backed_up'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.primaryGreen,
                        title: Text(l10n.t('auto_backup')),
                        subtitle: Text(l10n.t('auto_backup_subtitle')),
                        value: user.autoBackupEnabled,
                        onChanged: (val) => controller.updateProfile(
                          user.copyWith(autoBackupEnabled: val),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _backingUp
                                  ? null
                                  : () async {
                                      setState(() => _backingUp = true);
                                      try {
                                        await controller.runEncryptedBackup(
                                            mode: 'manual');
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content:
                                                  Text(l10n.t('backup_success')),
                                            ),
                                          );
                                        }
                                      } finally {
                                        if (mounted) {
                                          setState(() => _backingUp = false);
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.cloud_upload_outlined,
                                  size: 18),
                              label: Text(l10n.t('backup_now')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _backingUp
                                  ? null
                                  : () async {
                                      try {
                                        await controller
                                            .restoreEncryptedBackup();
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  l10n.t('restore_success')),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(e
                                                  .toString()
                                                  .replaceFirst(
                                                      'Exception: ', '')),
                                            ),
                                          );
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.cloud_download_outlined,
                                  size: 18),
                              label: Text(l10n.t('restore_backup')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  color: AppColors.mintSoft,
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          color: AppColors.primaryGreenDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.t('about_app'),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.t('created_by')} ${l10n.t('developer_name')}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              '${l10n.t('app_name')} • ${l10n.t('app_version')}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.statusMissed,
                    side: const BorderSide(color: AppColors.statusMissed),
                  ),
                  onPressed: controller.logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.t('sign_out')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
