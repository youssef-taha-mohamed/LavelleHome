import '../../../../shared/widgets/shared_widgets.dart';
import '../../data/repository/plans_repository.dart';
import '../cubits/plan/plans_cubit.dart';
import 'plan_details_screen.dart';
import 'widgets/plan_card.dart';

/// قائمة خطط الاشتراك. [laundryId] يعرض خطط مغسلة بعينها فقط.
Future<void> openSubscriptionPlans(BuildContext context, {String? laundryId}) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SubscriptionPlansScreen(laundryId: laundryId),
    ),
  );
}

class SubscriptionPlansScreen extends StatelessWidget {
  final String? laundryId;

  const SubscriptionPlansScreen({super.key, this.laundryId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PlansCubit(const MockPlansRepository(), laundryId: laundryId)..load(),
      child: _PlansView(forLaundry: laundryId != null),
    );
  }
}

class _PlansView extends StatelessWidget {
  final bool forLaundry;

  const _PlansView({required this.forLaundry});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;
    final cubit = context.read<PlansCubit>();

    return Scaffold(
      body: RefreshIndicator(
        edgeOffset: topInset + 60,
        onRefresh: () => cubit.load(silent: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LavelleHeroBackground(
                  height: topInset + 175,
                  showBubbles: false,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, topInset + 8, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    MainText(
                      l10n.subscription_plans_title,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 6),
                    MainText(
                      l10n.subscription_plans_subtitle,
                      fontSize: 13.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(height: 28),
                    BlocBuilder<PlansCubit, PlansState>(
                      builder: (context, state) =>
                          _Body(state: state, forLaundry: forLaundry),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final PlansState state;
  final bool forLaundry;

  const _Body({required this.state, required this.forLaundry});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlansCubit>();
    final l10n = context.l10n;

    switch (state.status) {
      case LavelleViewStatus.loading:
        return const LavelleSkeletonList(itemCount: 3);
      case LavelleViewStatus.error:
        return LavelleErrorView(onRetry: cubit.load);
      case LavelleViewStatus.noConnection:
        return LavelleErrorView(onRetry: cubit.load, isNoConnection: true);
      case LavelleViewStatus.empty:
      case LavelleViewStatus.success:
        if (state.plans.isEmpty) {
          // ليست كل المغاسل تقدم اشتراكات
          return LavelleStateView(
            icon: Icons.workspace_premium_outlined,
            title: l10n.plans_empty_title,
            message: forLaundry
                ? l10n.plans_empty_laundry
                : l10n.plans_empty_message,
          );
        }
        return Column(
          spacing: 12,
          children: [
            for (final p in state.plans)
              PlanCard(
                plan: p,
                onTap: () => openPlanDetails(context, planId: p.id, preview: p),
              ),
          ],
        );
    }
  }
}
