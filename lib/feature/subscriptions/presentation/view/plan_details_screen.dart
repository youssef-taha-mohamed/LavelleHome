import '../../../../shared/widgets/shared_widgets.dart';
import '../../../laundry/data/module/laundry_model.dart';
import '../../../laundry/presentation/view/laundry_details_screen.dart';
import '../../../laundry/presentation/view/widgets/lundry_card.dart';
import '../../../order/presentation/order_formatters.dart';
import '../../data/repository/plans_repository.dart';
import '../../domain/entities/subscription_plan.dart';
import '../cubits/details/plan_details_cubit.dart';

/// يفتح تفاصيل خطة. [preview] (اختياري) من القائمة ليظهر المحتوى فوراً.
Future<void> openPlanDetails(
  BuildContext context, {
  required String planId,
  SubscriptionPlan? preview,
}) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PlanDetailsScreen(planId: planId, preview: preview),
    ),
  );
}

class PlanDetailsScreen extends StatelessWidget {
  final String planId;
  final SubscriptionPlan? preview;

  const PlanDetailsScreen({super.key, required this.planId, this.preview});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlanDetailsCubit(
        const MockPlansRepository(),
        planId,
        preview: preview,
      )..load(),
      child: const _DetailsView(),
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView();

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;

    return BlocBuilder<PlanDetailsCubit, PlanDetailsState>(
      builder: (context, state) {
        final plan = state.plan;

        return Scaffold(
          bottomNavigationBar: plan == null ? null : _ActionBar(plan: plan),
          body: SingleChildScrollView(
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
                    spacing: 18,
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
                      MainText(
                        l10n.plan_details,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 4),
                      if (plan != null)
                        _Content(plan: plan)
                      else if (state.status == LavelleViewStatus.loading)
                        const LavelleSkeletonList(itemCount: 2)
                      else
                        LavelleErrorView(
                          onRetry: context.read<PlanDetailsCubit>().load,
                          isNoConnection:
                              state.status == LavelleViewStatus.noConnection,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  final SubscriptionPlan plan;

  const _Content({required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = LavelleTheme.of(context);
    final p = plan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        _PlanHero(plan: p),
        if (p.description != null)
          MainText(p.description!, fontSize: 13.5, color: t.subText),
        _LaundryRow(plan: p),
        if (p.benefits.isNotEmpty)
          _Section(
            title: l10n.plan_benefits,
            child: LavelleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  for (final b in p.benefits)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 19,
                          color: t.accent,
                        ),
                        Expanded(
                          child: MainText(b, fontSize: 14, color: t.text),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        if (p.services.isNotEmpty)
          _Section(
            title: l10n.offer_applies_to,
            child: LavelleCard(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
              child: Column(
                children: [
                  for (var i = 0; i < p.services.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        color: t.border.withValues(alpha: 0.6),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        spacing: 12,
                        children: [
                          LavelleIconBadge(
                            icon: p.services[i].icon,
                            size: 38,
                            filled: false,
                          ),
                          Expanded(
                            child: MainText(
                              laundryServiceLabel(context, p.services[i]),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: t.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        // الشروط فقط لو أرسلها الـ backend (لا نخترع شروطاً أو تجديداً تلقائياً)
        if (p.terms.isNotEmpty)
          _Section(
            title: l10n.offer_terms,
            child: LavelleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  for (final term in p.terms)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: t.accent,
                            ),
                          ),
                        ),
                        Expanded(
                          child: MainText(term, fontSize: 13.5, color: t.text),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        LavelleSectionHeader(title: title),
        child,
      ],
    );
  }
}

/// الاسم + السعر + المدة (+ نص مميز)
class _PlanHero extends StatelessWidget {
  final SubscriptionPlan plan;

  const _PlanHero({required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = plan;

    Widget stat(String label, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            MainText(
              label,
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.8),
            ),
            MainText(
              value,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LavelleRadius.xl),
        gradient: LavelleGradients.primary,
        boxShadow: [
          BoxShadow(
            color: MyColors.primaryColor.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: MainText(
                  p.name,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              if (p.highlight != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: MainText(
                    p.highlight!,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          Row(
            spacing: 10,
            children: [
              stat(
                l10n.plan_price,
                '${formatMoney(p.price)} ${l10n.currency_egp}',
              ),
              stat(
                l10n.plan_duration,
                '${p.durationDays} ${l10n.plan_days_unit}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LaundryRow extends StatelessWidget {
  final SubscriptionPlan plan;

  const _LaundryRow({required this.plan});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final name = plan.laundryName;
    final initial = name.trim().isEmpty ? '?' : name.trim().substring(0, 1);

    return LavelleCard(
      padding: const EdgeInsets.all(12),
      onTap: () => openLaundryDetails(context, id: plan.laundryId),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LavelleGradients.primary,
            ),
            child: MainText(
              initial.toUpperCase(),
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                MainText(
                  l10n.plan_laundry_label,
                  fontSize: 12,
                  color: t.subText,
                ),
                MainText(
                  name,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: t.text,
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

/// زر "اشترك" معطّل حالياً (الشراء مرتبط بالدفع المؤجل) + عرض المغسلة
class _ActionBar extends StatelessWidget {
  final SubscriptionPlan plan;

  const _ActionBar({required this.plan});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        border: Border(top: BorderSide(color: t.border)),
        boxShadow: [
          BoxShadow(
            color: t.shadow,
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: LavelleButton(
                      title: l10n.view_laundry,
                      variant: LavelleButtonVariant.secondary,
                      onTap: () =>
                          openLaundryDetails(context, id: plan.laundryId),
                    ),
                  ),
                  Expanded(
                    child: LavelleButton(
                      title: l10n.plan_subscribe,
                      isDimmed: true,
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.plan_subscribe_soon)),
                      ),
                    ),
                  ),
                ],
              ),
              MainText(
                l10n.plan_subscribe_soon,
                fontSize: 12,
                color: t.subText,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
