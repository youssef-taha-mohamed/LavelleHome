import 'package:intl/intl.dart';
import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../laundry/data/laundry_details.dart';
import '../../../../laundry/data/module/laundry_model.dart';
import '../../../../laundry/presentation/view/widgets/lundry_card.dart';
import '../../../domain/entities/offer.dart';

/// كارت عرض. يميّز بصرياً بين عرض المنصة (إطار ذهبي وشارة "عرض من لافيل")
/// وعرض المغسلة (اسمها). الضغط على الكارت يفتح تفاصيل العرض، وزر الإجراء حسب النوع.
class OfferCard extends StatelessWidget {
  final Offer offer;
  final String actionLabel;
  final VoidCallback onTap;
  final VoidCallback onAction;

  const OfferCard({
    super.key,
    required this.offer,
    required this.actionLabel,
    required this.onTap,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final o = offer;
    final isPlatform = o.source == OfferSource.platform;
    final locale = Localizations.localeOf(context).toString();

    final kindLabel = switch (o.kind) {
      OfferKind.discount => l10n.offer_kind_discount,
      OfferKind.package => l10n.offer_kind_package,
      OfferKind.subscription => l10n.offer_kind_subscription,
    };

    return LavelleCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      borderColor: isPlatform
          ? MyColors.goldAccent.withValues(alpha: 0.6)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              if (o.highlight != null) _Highlight(text: o.highlight!),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (isPlatform)
                          LavelleChip(
                            label: l10n.promo_platform,
                            icon: Icons.auto_awesome_rounded,
                            tone: LavelleTone.warning,
                          )
                        else if (o.laundryName != null)
                          LavelleChip(
                            label: o.laundryName!,
                            icon: Icons.storefront_rounded,
                          ),
                        LavelleChip(
                          label: kindLabel,
                          tone: LavelleTone.neutral,
                        ),
                      ],
                    ),
                    MainText(
                      o.title,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: t.text,
                    ),
                    if (o.description != null)
                      MainText(
                        o.description!,
                        fontSize: 12.5,
                        color: t.subText,
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (o.services.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in o.services)
                  LavelleChip(
                    label: laundryServiceLabel(context, s),
                    icon: s.icon,
                  ),
              ],
            ),
          if (o.validUntil != null)
            Row(
              spacing: 8,
              children: [
                Icon(Icons.event_outlined, size: 16, color: t.subText),
                Expanded(
                  child: MainText(
                    '${l10n.valid_until} ${DateFormat.yMMMd(locale).format(o.validUntil!)}',
                    fontSize: 12,
                    color: t.subText,
                  ),
                ),
                if (o.endingSoon)
                  LavelleChip(
                    label: l10n.offer_ending_soon,
                    tone: LavelleTone.danger,
                    icon: Icons.timer_outlined,
                  ),
              ],
            ),
          LavelleButton(
            title: actionLabel,
            icon: Icons.arrow_forward_rounded,
            height: 46,
            onTap: onAction,
          ),
        ],
      ),
    );
  }
}

/// مربع ذهبي بنص العرض الجاهز (مثل 20% أو مجاناً)
class _Highlight extends StatelessWidget {
  final String text;

  const _Highlight({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 66,
      height: 66,
      padding: const EdgeInsets.all(6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [MyColors.goldAccent, MyColors.warning400],
        ),
        boxShadow: [
          BoxShadow(
            color: MyColors.goldAccent.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: MainText(
          text,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: MyColors.navyColor,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
