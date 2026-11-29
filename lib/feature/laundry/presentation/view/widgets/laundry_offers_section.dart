import 'dart:ui' show ImageFilter;
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../data/laundry_details.dart';

class LaundryOffersSection extends StatelessWidget {
  final List<LaundryOffer> offers;
  final ValueChanged<LaundryOffer> onOfferTap;

  const LaundryOffersSection({
    super.key,
    required this.offers,
    required this.onOfferTap,
  });

  @override
  Widget build(BuildContext context) {
    if (offers.length == 1) {
      return _GlassOfferVoucher(
        offer: offers.first,
        onTap: () => onOfferTap(offers.first),
      );
    }

    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: offers.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final o = offers[index];
          return SizedBox(
            width: 284,
            child: _GlassOfferVoucher(
              offer: o,
              onTap: () => onOfferTap(o),
            ),
          );
        },
      ),
    );
  }
}

class _GlassOfferVoucher extends StatelessWidget {
  final LaundryOffer offer;
  final VoidCallback onTap;

  const _GlassOfferVoucher({required this.offer, required this.onTap});

  (IconData, String, Color) _meta(BuildContext context) {
    final l10n = context.l10n;
    switch (offer.kind) {
      case OfferKind.discount:
        return (
          Icons.percent_rounded,
          l10n.offer_kind_discount,
          const Color(0xFFEA580C),
        );
      case OfferKind.package:
        return (
          Icons.inventory_2_outlined,
          l10n.offer_kind_package,
          const Color(0xFF0D9488),
        );
      case OfferKind.subscription:
        return (
          Icons.workspace_premium_outlined,
          l10n.offer_kind_subscription,
          const Color(0xFFD97706),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final (icon, kindLabel, accent) = _meta(context);
    final isInteractive = offer.kind == OfferKind.subscription;
    final locale = Localizations.localeOf(context).toString();
    final validity = offer.validUntil == null
        ? null
        : '${l10n.valid_until} ${DateFormat.yMMMd(locale).format(offer.validUntil!)}';
    final cardRadius = BorderRadius.circular(26);

    return Container(
      decoration: BoxDecoration(
        borderRadius: cardRadius,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.16),
            blurRadius: 18,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: cardRadius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isInteractive ? onTap : null,
            borderRadius: cardRadius,
            child: Stack(
              children: [
                // هالات لونية خلف الزجاج لإبراز التأثير الزجاجي
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [
                          accent.withValues(alpha: 0.16),
                          t.accent.withValues(alpha: 0.06),
                          accent.withValues(alpha: 0.10),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: -28,
                  end: -20,
                  child: Container(
                    width: 106,
                    height: 106,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.22),
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: -30,
                  start: -16,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.14),
                    ),
                  ),
                ),

                // الطبقة الزجاجية المصقولة
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: cardRadius,
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [
                          Colors.white.withValues(alpha: 0.72),
                          t.card.withValues(alpha: 0.50),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.82),
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 10,
                      children: [
                        // الصف العلوي: ميدالية الأيقونة + شارة النوع + سهم التفاعل
                        Row(
                          spacing: 10,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    accent,
                                    Color.lerp(accent, Colors.black, 0.16)!,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.30),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(icon, size: 20, color: Colors.white),
                            ),
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.70,
                                      ),
                                    ),
                                  ),
                                  child: MainText(
                                    kindLabel,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ),
                            if (isInteractive)
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.75),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: accent,
                                ),
                              ),
                          ],
                        ),

                        // العنوان والوصف
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            MainText(
                              offer.title,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: t.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (offer.description != null)
                              MainText(
                                offer.description!,
                                fontSize: 12,
                                color: t.subText,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),

                        // تاريخ الصلاحية
                        if (validity != null)
                          Row(
                            spacing: 5,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: accent,
                              ),
                              Expanded(
                                child: MainText(
                                  validity,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: t.subText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
