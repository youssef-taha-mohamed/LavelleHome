import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../laundry/data/module/laundry_model.dart';
import '../../../../laundry/presentation/view/widgets/lundry_card.dart';
import '../../../../order/presentation/order_formatters.dart';
import '../../../domain/entities/subscription_plan.dart';

class PlanCard extends StatelessWidget {
  final SubscriptionPlan plan;
  final VoidCallback onTap;

  const PlanCard({super.key, required this.plan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final p = plan;
    final shownBenefits = p.benefits.take(3).toList();

    return LavelleCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    LavelleChip(
                      label: p.laundryName,
                      icon: Icons.storefront_rounded,
                    ),
                    MainText(
                      p.name,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.text,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 2,
                children: [
                  MainText(
                    '${formatMoney(p.price)} ${l10n.currency_egp}',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: t.accent,
                  ),
                  MainText(
                    '${p.durationDays} ${l10n.plan_days_unit}',
                    fontSize: 12,
                    color: t.subText,
                  ),
                ],
              ),
            ],
          ),
          if (shownBenefits.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                for (final b in shownBenefits)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 17,
                        color: t.accent,
                      ),
                      Expanded(child: MainText(b, fontSize: 13, color: t.text)),
                    ],
                  ),
              ],
            ),
          if (p.services.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in p.services)
                  LavelleChip(
                    label: laundryServiceLabel(context, s),
                    icon: s.icon,
                    tone: LavelleTone.neutral,
                  ),
              ],
            ),
          Row(
            children: [
              MainText(
                l10n.plan_view_details,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: t.accent,
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, size: 16, color: t.accent),
            ],
          ),
        ],
      ),
    );
  }
}
