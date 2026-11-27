import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/language_switch_pill.dart';
import '../../core/widgets/medifolder_bottom_nav.dart';
import '../../core/widgets/mint_gradient_scaffold.dart';
import '../../core/widgets/quick_add_sheet.dart';
import '../../state/app_controller.dart';
import '../appointments/appointments_screen.dart';
import '../calendar/calendar_schedule_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../medicines/medicines_library_screen.dart';
import '../profile/profile_settings_screen.dart';
import '../records/records_hub_screen.dart';
import '../search/global_search_screen.dart';

/// Main 5-section navigation shell hosting Home, Calendar, Records, Medicines, and Profile,
/// plus the minimalist side drawer with quick EN/Bangla language switch.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tabIndex = 0;

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  void _openQuickAdd() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const QuickAddSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);
    final user = controller.currentUser;

    final screens = [
      DashboardScreen(
        onOpenDrawer: _openDrawer,
        onSwitchTab: (i) => setState(() => _tabIndex = i),
      ),
      CalendarScheduleScreen(
        onOpenDrawer: _openDrawer,
        onAvatarTap: () => setState(() => _tabIndex = 4),
      ),
      RecordsHubScreen(
        onOpenDrawer: _openDrawer,
        onAvatarTap: () => setState(() => _tabIndex = 4),
      ),
      MedicinesLibraryScreen(
        onOpenDrawer: _openDrawer,
        onAvatarTap: () => setState(() => _tabIndex = 4),
      ),
      ProfileSettingsScreen(onOpenDrawer: _openDrawer),
    ];

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      backgroundColor: AppColors.surfaceWhite,
      drawer: Drawer(
        backgroundColor: AppColors.surfaceWhite,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: const BoxDecoration(
                  gradient: AppColors.screenMintGradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/icon/app_icon.png',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const LanguageSwitchPill(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      user?.fullName ?? 'MediAlert User',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      user?.email ?? '',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.search_rounded),
                title: Text(l10n.t('global_search')),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GlobalSearchScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.event_available_rounded),
                title: Text(l10n.t('appointments')),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AppointmentsScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(l10n.t('nav_records')),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _tabIndex = 2);
                },
              ),
              ListTile(
                leading: const Icon(Icons.medication_outlined),
                title: Text(l10n.t('nav_medicines')),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _tabIndex = 3);
                },
              ),
              const Spacer(),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded,
                    color: AppColors.statusMissed),
                title: Text(
                  l10n.t('sign_out'),
                  style: const TextStyle(color: AppColors.statusMissed),
                ),
                onTap: () {
                  Navigator.pop(context);
                  controller.logout();
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Text(
                  '${l10n.t('created_by')} ${l10n.t('developer_name')} • ${l10n.t('app_version')}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: MintGradientScaffold(
        body: IndexedStack(
          index: _tabIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: MediFolderBottomNav(
        currentIndex: _tabIndex,
        onTap: (index) => setState(() => _tabIndex = index),
        onAddPressed: _openQuickAdd,
      ),
    );
  }
}
