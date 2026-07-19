import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/widgets/glassmorphism_card.dart';
import '../../horoscope/providers/horoscope_providers.dart';
import 'widgets/zodiac_selector.dart';

class PeriodHoroscopeScreen extends ConsumerWidget {
  const PeriodHoroscopeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sign = ref.watch(selectedSignProvider);
    final period = ref.watch(selectedPeriodProvider);
    final tabIndex = ref.watch(selectedHoroscopeTabProvider);
    final horoscope = ref.watch(
      periodHoroscopeProvider((sign: sign.name, period: period)),
    );

    final tabs = ['Career', 'Love', 'Health', 'Finance'];
    final predictions = [
      horoscope.careerPrediction,
      horoscope.lovePrediction,
      horoscope.healthPrediction,
      horoscope.financePrediction,
    ];
    final icons = [
      Icons.work_rounded,
      Icons.favorite_rounded,
      Icons.health_and_safety_rounded,
      Icons.account_balance_wallet_rounded,
    ];

    return Scaffold(
      appBar: AppBar(title: Text('${sign.name} Horoscope')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ZodiacSelector(compact: true),
            const SizedBox(height: AppDecorations.cardGap),
            _PeriodSelector(),
            const SizedBox(height: AppDecorations.cardGap),
            _TabBar(
              tabs: tabs,
              selected: tabIndex,
              onChanged: (i) =>
                  ref.read(selectedHoroscopeTabProvider.notifier).state = i,
            ),
            const SizedBox(height: AppDecorations.cardGap),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GlassmorphismCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          icons[tabIndex],
                          color: AppColors.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${tabs[tabIndex]} Prediction',
                          style: AppTextStyles.heading3(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(predictions[tabIndex], style: AppTextStyles.body()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _PeriodSelector extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedPeriodProvider);
    final periods = ['weekly', 'monthly', 'yearly'];
    final labels = ['This Week', 'This Month', 'This Year'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(3, (i) {
          final isSelected = selected == periods[i];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: i > 0 ? 8.0 : 0,
                right: i < 2 ? 8.0 : 0,
              ),
              child: GestureDetector(
                onTap: () => ref.read(selectedPeriodProvider.notifier).state =
                    periods[i],
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: AppTextStyles.button(
                      color: isSelected ? Colors.white : AppColors.onBackground,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onChanged;

  const _TabBar({
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = selected == index;
          return GestureDetector(
            onTap: () => onChanged(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                tabs[index],
                style: AppTextStyles.bodySmall(
                  color: isSelected ? AppColors.primary : AppColors.subtitle,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
