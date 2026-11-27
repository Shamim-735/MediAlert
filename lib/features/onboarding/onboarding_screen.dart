import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/language_switch_pill.dart';
import '../../core/widgets/mint_gradient_scaffold.dart';
import '../../state/app_controller.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);

    final pages = [
      (
        icon: Icons.alarm_on_rounded,
        badgeColor: AppColors.pillMintBg,
        iconColor: AppColors.primaryGreenDark,
        title: l10n.t('onb_title_1'),
        desc: l10n.t('onb_desc_1'),
      ),
      (
        icon: Icons.shield_outlined,
        badgeColor: AppColors.pillBlueBg,
        iconColor: AppColors.pillBlueText,
        title: l10n.t('onb_title_2'),
        desc: l10n.t('onb_desc_2'),
      ),
      (
        icon: Icons.cloud_done_outlined,
        badgeColor: AppColors.pillPurpleBg,
        iconColor: AppColors.pillPurpleText,
        title: l10n.t('onb_title_3'),
        desc: l10n.t('onb_desc_3'),
      ),
    ];

    return MintGradientScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const LanguageSwitchPill(),
                  TextButton(
                    onPressed: controller.completeOnboarding,
                    child: Text(l10n.t('skip')),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final item = pages[index];
                    return Center(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.xxl,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 108,
                              height: 108,
                              decoration: BoxDecoration(
                                color: item.badgeColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item.icon,
                                size: 52,
                                color: item.iconColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              item.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              item.desc,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i
                          ? AppColors.primaryGreen
                          : AppColors.primaryGreen.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_page < pages.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    } else {
                      controller.completeOnboarding();
                    }
                  },
                  child: Text(
                    _page == pages.length - 1
                        ? l10n.t('get_started')
                        : l10n.t('next'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
