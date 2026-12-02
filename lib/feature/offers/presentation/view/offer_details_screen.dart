import 'package:intl/intl.dart';
import '../../../../core/style/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/main_text.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../laundry/data/laundry_details.dart';
import '../../../laundry/data/module/laundry_model.dart';
import '../../../laundry/presentation/view/laundry_details_screen.dart';
import '../../../laundry/presentation/view/widgets/lundry_card.dart';
import '../../domain/entities/offer.dart';
import 'widgets/offer_actions.dart';

/// يفتح تفاصيل عرض. البيانات كاملة من قائمة العروض، فلا نحتاج طلباً إضافياً.
Future<void> openOfferDetails(BuildContext context, {required Offer offer}) {
  return Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => OfferDetailsScreen(offer: offer)),
  );
}

class OfferDetailsScreen extends StatelessWidget {
  final Offer offer;

  const OfferDetailsScreen({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;
    final o = offer;

    return Scaffold(
      bottomNavigationBar: _ActionBar(offer: o),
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
                    child: const _BackButton(),
                  ),
                  MainText(
                    l10n.offer_details,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 4),
                  _OfferHero(offer: o),
                  if (o.laundryId != null && o.laundryName != null)
                    _LaundryRow(offer: o),
                  _Section(
                    title: l10n.offer_applies_to,
                    child: _ServicesCard(offer: o),
                  ),
                  if (o.validUntil != null)
                    _Section(
                      title: l10n.offer_validity,
                      child: _ValidityCard(offer: o),
                    ),
                  if (o.terms.isNotEmpty)
                    _Section(
                      title: l10n.offer_terms,
                      child: _TermsCard(terms: o.terms),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 18,
        ),
      ),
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
      children: [LavelleSectionHeader(title: title), child],
    );
  }
}

// ═════════════════════════════════════════════════════════════
// بطاقة العرض الكبيرة: ذهبية للمنصة، كحلية للمغسلة
// ═════════════════════════════════════════════════════════════

class _OfferHero extends StatelessWidget {
  final Offer offer;

  const _OfferHero({required this.offer});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final o = offer;
    final isPlatform = o.source == OfferSource.platform;
    final fg = isPlatform ? MyColors.navyColor : Colors.white;

    final kindLabel = switch (o.kind) {
      OfferKind.discount => l10n.offer_kind_discount,
      OfferKind.package => l10n.offer_kind_package,
      OfferKind.subscription => l10n.offer_kind_subscription,
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LavelleRadius.xl),
        gradient: isPlatform
            ? const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [MyColors.goldAccent, MyColors.warning400],
              )
            : LavelleGradients.primary,
        boxShadow: [
          BoxShadow(
            color: (isPlatform ? MyColors.goldAccent : MyColors.primaryColor)
                .withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Tag(
                label: isPlatform ? l10n.promo_platform : (o.laundryName ?? kindLabel),
                icon: isPlatform ? Icons.auto_awesome_rounded : Icons.storefront_rounded,
                color: fg,
              ),
              _Tag(label: kindLabel, color: fg),
            ],
          ),
          if (o.highlight != null)
            MainText(
              o.highlight!,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          MainText(
            o.title,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: fg,
          ),
          if (o.description != null)
            MainText(
              o.description!,
              fontSize: 13.5,
              color: fg.withValues(alpha: 0.85),
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;

  const _Tag({required this.label, this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          if (icon != null) Icon(icon, size: 14, color: color),
          MainText(label, fontSize: 11.5, fontWeight: FontWeight.w700, color: color),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// المغسلة / الخدمات / الصلاحية / الشروط
// ═════════════════════════════════════════════════════════════

class _LaundryRow extends StatelessWidget {
  final Offer offer;

  const _LaundryRow({required this.offer});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final name = offer.laundryName!;
    final initial = name.trim().isEmpty ? '?' : name.trim().substring(0, 1);

    return LavelleCard(
      padding: const EdgeInsets.all(12),
      onTap: () => openLaundryDetails(context, id: offer.laundryId!),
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
                MainText(l10n.offer_laundry_label, fontSize: 12, color: t.subText),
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

class _ServicesCard extends StatelessWidget {
  final Offer offer;

  const _ServicesCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    // قائمة فارغة = كل الخدمات
    if (offer.services.isEmpty) {
      return LavelleCard(
        child: Row(
          spacing: 12,
          children: [
            const LavelleIconBadge(
              icon: Icons.local_laundry_service_rounded,
              size: 40,
              filled: false,
            ),
            Expanded(
              child: MainText(
                l10n.offer_all_services,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: t.text,
              ),
            ),
          ],
        ),
      );
    }

    return LavelleCard(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Column(
        children: [
          for (var i = 0; i < offer.services.length; i++) ...[
            if (i > 0) Divider(height: 1, color: t.border.withValues(alpha: 0.6)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                spacing: 12,
                children: [
                  LavelleIconBadge(
                    icon: offer.services[i].icon,
                    size: 38,
                    filled: false,
                  ),
                  Expanded(
                    child: MainText(
                      laundryServiceLabel(context, offer.services[i]),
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
    );
  }
}

class _ValidityCard extends StatelessWidget {
  final Offer offer;

  const _ValidityCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();

    return LavelleCard(
      child: Row(
        spacing: 12,
        children: [
          const LavelleIconBadge(icon: Icons.event_outlined, size: 40, filled: false),
          Expanded(
            child: MainText(
              '${l10n.valid_until} ${DateFormat.yMMMMd(locale).format(offer.validUntil!)}',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: t.text,
            ),
          ),
          if (offer.endingSoon)
            LavelleChip(
              label: l10n.offer_ending_soon,
              tone: LavelleTone.danger,
              icon: Icons.timer_outlined,
            ),
        ],
      ),
    );
  }
}

class _TermsCard extends StatelessWidget {
  final List<String> terms;

  const _TermsCard({required this.terms});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return LavelleCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          for (final term in terms)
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
    );
  }
}

// ═════════════════════════════════════════════════════════════
// الإجراء الرئيسي
// ═════════════════════════════════════════════════════════════

class _ActionBar extends StatelessWidget {
  final Offer offer;

  const _ActionBar({required this.offer});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        border: Border(top: BorderSide(color: t.border)),
        boxShadow: [
          BoxShadow(color: t.shadow, blurRadius: 24, offset: const Offset(0, -6)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: LavelleButton(
            title: offerActionLabel(context, offer),
            icon: Icons.arrow_forward_rounded,
            onTap: () => runOfferAction(context, offer),
          ),
        ),
      ),
    );
  }
}