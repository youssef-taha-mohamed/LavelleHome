import '../../../../shared/widgets/shared_widgets.dart';
import '../../../botttom_nav_bar/provider/nav_bar.dart';
import '../../data/repository/offers_repository.dart';
import '../cubit/offers_cubit.dart';
import 'offer_details_screen.dart';
import 'widgets/offer_actions.dart';
import 'widgets/offer_card.dart';

void _comingSoon(BuildContext context, String step) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$step — next step')));
}

/// تبويب "العروض". متاح للضيف أيضاً (تصفح فقط).
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OffersCubit(const MockOffersRepository())..load(),
      child: const _OffersView(),
    );
  }
}

class _OffersView extends StatelessWidget {
  const _OffersView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OffersCubit>();
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: RefreshIndicator(
        edgeOffset: topInset + 60,
        onRefresh: () => cubit.load(silent: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LavelleHeroBackground(
                  height: topInset + 170,
                  showBubbles: false,
                ),
              ),
              BlocBuilder<OffersCubit, OffersState>(
                builder: (context, state) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(8, topInset + 16, 8, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MainText(
                          l10n.nav_offers,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 22),
                        _FilterTabs(state: state),
                        const SizedBox(height: 16),
                        // TODO(خطوة 18): افتح قائمة خطط الاشتراك
                        _PlansEntry(
                          onTap: () => _comingSoon(
                            context,
                            'Step 18 · Subscription plans',
                          ),
                        ),
                        const SizedBox(height: 16),
                        _OffersBody(state: state),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// الفلتر: الكل / من لافيل / من المغاسل
// ═════════════════════════════════════════════════════════════

class _FilterTabs extends StatelessWidget {
  final OffersState state;

  const _FilterTabs({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<OffersCubit>();

    final tabs = <(OffersFilter, String)>[
      (OffersFilter.all, l10n.offers_filter_all),
      (OffersFilter.platform, l10n.offers_filter_platform),
      (OffersFilter.laundry, l10n.offers_filter_laundries),
    ];

    return LavelleCard(
      padding: const EdgeInsets.all(6),
      child: Row(
        spacing: 6,
        children: [
          for (final tab in tabs)
            Expanded(
              child: _Pill(
                label: tab.$2,
                selected: state.filter == tab.$1,
                onTap: () => cubit.selectFilter(tab.$1),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final radius = BorderRadius.circular(LavelleRadius.md);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: selected ? LavelleGradients.primary : null,
        boxShadow: selected
            ? [
                BoxShadow(
                  color: t.accent.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: MainText(
                  label,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? Colors.white : t.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlansEntry extends StatelessWidget {
  final VoidCallback onTap;

  const _PlansEntry({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return LavelleCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        spacing: 12,
        children: [
          const LavelleIconBadge(
            icon: Icons.workspace_premium_outlined,
            size: 44,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                MainText(
                  l10n.subscription_plans_title,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                ),
                MainText(
                  l10n.subscription_plans_subtitle,
                  fontSize: 12.5,
                  color: t.subText,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: t.subText),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// المحتوى حسب الحالة
// ═════════════════════════════════════════════════════════════

class _OffersBody extends StatelessWidget {
  final OffersState state;

  const _OffersBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OffersCubit>();
    final l10n = context.l10n;

    final Widget body;
    switch (state.status) {
      case LavelleViewStatus.loading:
        body = const LavelleSkeletonList(itemCount: 3);
        break;
      case LavelleViewStatus.error:
        body = LavelleErrorView(onRetry: cubit.load);
        break;
      case LavelleViewStatus.noConnection:
        body = LavelleErrorView(onRetry: cubit.load, isNoConnection: true);
        break;
      case LavelleViewStatus.empty:
      case LavelleViewStatus.success:
        final list = state.visible;
        if (list.isEmpty) {
          body = LavelleStateView(
            icon: Icons.local_offer_outlined,
            title: l10n.offers_empty_title,
            message: state.filter == OffersFilter.all
                ? l10n.offers_empty_message
                : l10n.offers_empty_filtered,
            actionLabel: l10n.browse_laundries,
            onAction: () =>
                context.read<NavigationProvider>().changeIndex(NavTab.home),
          );
        } else {
          body = Column(
            spacing: 12,
            children: [
              for (final o in list)
                OfferCard(
                  offer: o,
                  actionLabel: offerActionLabel(context, o),
                  onTap: () => openOfferDetails(context, offer: o),
                  onAction: () => runOfferAction(context, o),
                ),
            ],
          );
        }
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(
        key: ValueKey<String>('${state.status.name}-${state.filter.name}'),
        child: body,
      ),
    );
  }
}
