import 'dart:ui' show ImageFilter;
import 'package:intl/intl.dart';
import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../data/module/laundry_model.dart';
import '../../../data/laundry_details.dart';
import 'lundry_card.dart';

String _fmtPrice(double v) =>
    v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

String pricingUnitLabel(BuildContext context, PricingUnit unit) {
  final l10n = context.l10n;
  switch (unit) {
    case PricingUnit.piece:
      return l10n.unit_piece;
    case PricingUnit.kg:
      return l10n.unit_kg;
    case PricingUnit.squareMeter:
      return l10n.unit_sqm;
  }
}

// ═════════════════════════════════════════════════════════════
// أدوات مشتركة
// ═════════════════════════════════════════════════════════════

class DetailsSection extends StatelessWidget {
  final String title;
  final Widget child;

  const DetailsSection({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        LavelleSectionHeader(title: title),
        child,
      ],
    );
  }
}

/// بطاقة نص هادئة لحالة "لا توجد بيانات"
class _MutedCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MutedCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    return LavelleCard(
      child: Row(
        spacing: 12,
        children: [
          Icon(icon, color: t.subText),
          Expanded(child: MainText(text, fontSize: 13.5, color: t.subText)),
        ],
      ),
    );
  }
}

/// شريط تنبيه (مغلقة / غير متاحة)
class NoticeBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const NoticeBanner({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        spacing: 10,
        children: [
          Icon(icon, color: color, size: 22),
          Expanded(child: MainText(text, fontSize: 13, color: t.text)),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// الخدمات والأسعار
// ═════════════════════════════════════════════════════════════

class ServicesSection extends StatelessWidget {
  final List<ServiceGroup> groups;

  const ServicesSection({super.key, required this.groups});

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return _MutedCard(
        icon: Icons.local_laundry_service_outlined,
        text: context.l10n.services_not_listed,
      );
    }

    return Column(
      spacing: 10,
      children: [
        for (var i = 0; i < groups.length; i++)
          _ServiceGroupCard(group: groups[i], initiallyExpanded: i == 0),
      ],
    );
  }
}

class _ServiceGroupCard extends StatelessWidget {
  final ServiceGroup group;
  final bool initiallyExpanded;

  const _ServiceGroupCard({
    required this.group,
    required this.initiallyExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return LavelleCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          iconColor: t.accent,
          collapsedIconColor: t.subText,
          leading: LavelleIconBadge(
            icon: group.type?.icon ?? Icons.local_laundry_service_rounded,
            size: 40,
            filled: false,
          ),
          title: MainText(
            group.name,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: t.text,
          ),
          children: [
            for (var i = 0; i < group.items.length; i++) ...[
              if (i > 0)
                Divider(height: 1, color: t.border.withValues(alpha: 0.6)),
              _PriceRow(item: group.items[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final PriceItem item;

  const _PriceRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: MainText(
              item.name,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: t.text,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 2,
            children: [
              MainText(
                '${_fmtPrice(item.price)} ${l10n.currency_egp}',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: t.accent,
              ),
              MainText(
                pricingUnitLabel(context, item.unit),
                fontSize: 11,
                color: t.subText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// مواعيد العمل
// ═════════════════════════════════════════════════════════════

class HoursSection extends StatefulWidget {
  final List<WorkingDay>? hours; // null = غير متوفرة
  final LaundryStatus status;

  const HoursSection({super.key, required this.hours, required this.status});

  @override
  State<HoursSection> createState() => _HoursSectionState();
}

class _HoursSectionState extends State<HoursSection> {
  bool _expanded = false;

  // ترتيب الأسبوع المصري: السبت أولاً
  static const _order = [6, 7, 1, 2, 3, 4, 5];

  Color _statusAccent(BuildContext context) {
    final t = LavelleTheme.of(context);
    switch (widget.status) {
      case LaundryStatus.open:
        return const Color(0xFF0D9488);
      case LaundryStatus.closed:
        return const Color(0xFFDC2626);
      case LaundryStatus.unavailable:
        return const Color(0xFFD97706);
      case LaundryStatus.unknown:
        return t.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = LavelleTheme.of(context);
    final hours = widget.hours;

    if (hours == null || hours.isEmpty) {
      return _MutedCard(
        icon: Icons.schedule_rounded,
        text: l10n.hours_unavailable,
      );
    }

    final today = DateTime.now().weekday;
    final locale = Localizations.localeOf(context).toString();
    String dayName(int d) =>
        DateFormat.EEEE(locale).format(DateTime(2024, 1, d));
    String shortDay(int d) =>
        DateFormat.E(locale).format(DateTime(2024, 1, d));
    String time(TimeOfDay x) =>
        MaterialLocalizations.of(context).formatTimeOfDay(x);
    String range(WorkingDay d) =>
        d.isClosed ? l10n.closed_day : '${time(d.opens!)} – ${time(d.closes!)}';

    WorkingDay? dayOf(int d) {
      for (final x in hours) {
        if (x.weekday == d) return x;
      }
      return null;
    }

    final todayEntry = dayOf(today);
    final statusChip = laundryStatusChip(context, widget.status);
    final accent = _statusAccent(context);
    final cardRadius = BorderRadius.circular(26);

    return Container(
      decoration: BoxDecoration(
        borderRadius: cardRadius,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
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
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: cardRadius,
            child: Stack(
              children: [
                // هالة لونية خلف الزجاج حسب حالة الفتح
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [
                          accent.withValues(alpha: 0.14),
                          t.accent.withValues(alpha: 0.05),
                          accent.withValues(alpha: 0.08),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: -26,
                  end: -18,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.18),
                    ),
                  ),
                ),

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
                          Colors.white.withValues(alpha: 0.74),
                          t.card.withValues(alpha: 0.54),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.84),
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. الصف الرئيسي: ميدالية الساعة + مواعيد اليوم + الحالة + زر التوسيع
                        Row(
                          spacing: 12,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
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
                              child: const Icon(
                                Icons.schedule_rounded,
                                size: 22,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 3,
                                children: [
                                  Row(
                                    spacing: 6,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: MainText(
                                          l10n.today,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: accent,
                                        ),
                                      ),
                                      Flexible(
                                        child: MainText(
                                          dayName(today),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: t.subText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  MainText(
                                    todayEntry == null
                                        ? '—'
                                        : range(todayEntry),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: t.text,
                                  ),
                                ],
                              ),
                            ),
                            ?statusChip,
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.78),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.22),
                                ),
                              ),
                              child: AnimatedRotation(
                                turns: _expanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 220),
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // 2. شريط أيام الأسبوع السبعة المصغّر
                        Row(
                          spacing: 5,
                          children: [
                            for (final d in _order)
                              if (dayOf(d) != null)
                                Expanded(
                                  child: _WeekDayDotPill(
                                    label: shortDay(d),
                                    isToday: d == today,
                                    isClosed: dayOf(d)!.isClosed,
                                    accent: accent,
                                  ),
                                ),
                          ],
                        ),

                        // 3. الجدول الكامل للأسبوع عند التوسيع
                        AnimatedSize(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: _expanded
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Column(
                                    spacing: 6,
                                    children: [
                                      for (final d in _order)
                                        if (dayOf(d) != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 11,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: d == today
                                                  ? accent.withValues(
                                                      alpha: 0.13,
                                                    )
                                                  : Colors.white.withValues(
                                                      alpha: 0.55,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(13),
                                              border: Border.all(
                                                color: d == today
                                                    ? accent.withValues(
                                                        alpha: 0.30,
                                                      )
                                                    : Colors.white.withValues(
                                                        alpha: 0.75,
                                                      ),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 7,
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: dayOf(d)!.isClosed
                                                        ? MyColors.error
                                                        : (d == today
                                                              ? accent
                                                              : accent
                                                                    .withValues(
                                                                      alpha:
                                                                          0.45,
                                                                    )),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: MainText(
                                                    dayName(d),
                                                    fontSize: 13,
                                                    fontWeight: d == today
                                                        ? FontWeight.w800
                                                        : FontWeight.w600,
                                                    color: d == today
                                                        ? accent
                                                        : t.text,
                                                  ),
                                                ),
                                                MainText(
                                                  range(dayOf(d)!),
                                                  fontSize: 12.5,
                                                  fontWeight: d == today
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                                  color: dayOf(d)!.isClosed
                                                      ? MyColors.error
                                                      : (d == today
                                                            ? accent
                                                            : t.subText),
                                                ),
                                              ],
                                            ),
                                          ),
                                    ],
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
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

class _WeekDayDotPill extends StatelessWidget {
  final String label;
  final bool isToday;
  final bool isClosed;
  final Color accent;

  const _WeekDayDotPill({
    required this.label,
    required this.isToday,
    required this.isClosed,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final dotColor = isClosed
        ? MyColors.error
        : (isToday ? Colors.white : accent);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: isToday
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [accent, Color.lerp(accent, Colors.black, 0.16)!],
              )
            : null,
        color: isToday ? null : Colors.white.withValues(alpha: 0.62),
        border: Border.all(
          color: isToday ? accent : Colors.white.withValues(alpha: 0.80),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: MainText(
              label,
              fontSize: 10,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w700,
              color: isToday ? Colors.white : t.subText,
            ),
          ),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// الموقع
// ═════════════════════════════════════════════════════════════

class LocationSection extends StatelessWidget {
  final String? address;
  final bool hasCoordinates;
  final VoidCallback onOpenMap;
  final VoidCallback onDirections;

  const LocationSection({
    super.key,
    required this.address,
    required this.hasCoordinates,
    required this.onOpenMap,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = LavelleTheme.of(context);

    if (address == null && !hasCoordinates) {
      return _MutedCard(
        icon: Icons.location_off_outlined,
        text: l10n.location_info_unavailable,
      );
    }

    return LavelleCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (address != null)
            Row(
              spacing: 8,
              children: [
                Icon(Icons.location_on_rounded, color: t.accent, size: 20),
                Expanded(
                  child: MainText(
                    address!,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: t.text,
                  ),
                ),
              ],
            ),
          if (hasCoordinates) _MapPreview(onTap: onOpenMap),
          Row(
            spacing: 8,
            children: [
              Icon(Icons.directions_walk_rounded, size: 18, color: t.subText),
              Expanded(
                child: MainText(
                  l10n.visit_or_order_hint,
                  fontSize: 12.5,
                  color: t.subText,
                ),
              ),
            ],
          ),
          if (hasCoordinates)
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: LavelleButton(
                    title: l10n.show_on_map,
                    icon: Icons.map_outlined,
                    variant: LavelleButtonVariant.secondary,
                    height: 48,
                    onTap: onOpenMap,
                  ),
                ),
                Expanded(
                  child: LavelleButton(
                    title: l10n.get_directions,
                    icon: Icons.near_me_rounded,
                    height: 48,
                    onTap: onDirections,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// معاينة خريطة تصميمية (خطوط شوارع + دبوس). تُستبدل بخريطة حقيقية في خطوة 5.
class _MapPreview extends StatelessWidget {
  final VoidCallback onTap;

  const _MapPreview({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 150,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _MapPainter(isDark: t.isDark)),
            Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LavelleGradients.primary,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: MyColors.primaryColor.withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_laundry_service_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final bool isDark;

  _MapPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..color = isDark
          ? MyColors.skyBlue.withValues(alpha: 0.08)
          : MyColors.skyBlue.withValues(alpha: 0.14);
    canvas.drawRect(Offset.zero & size, bg);

    final minor = Paint()
      ..color = (isDark ? Colors.white : MyColors.primaryColor).withValues(
        alpha: 0.07,
      )
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), minor);
    }
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), minor);
    }

    final road = Paint()
      ..color = (isDark ? Colors.white : Colors.white).withValues(
        alpha: isDark ? 0.14 : 0.9,
      )
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height * 0.62),
      Offset(size.width, size.height * 0.34),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.3, 0),
      Offset(size.width * 0.46, size.height),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.78, 0),
      Offset(size.width * 0.66, size.height),
      road,
    );
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => old.isDark != isDark;
}

// ═════════════════════════════════════════════════════════════
// العروض
// ═════════════════════════════════════════════════════════════

class OffersSection extends StatelessWidget {
  final List<LaundryOffer> offers;
  final ValueChanged<LaundryOffer> onOfferTap;

  const OffersSection({
    super.key,
    required this.offers,
    required this.onOfferTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        for (final o in offers)
          _OfferCard(offer: o, onTap: () => onOfferTap(o)),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  final LaundryOffer offer;
  final VoidCallback onTap;

  const _OfferCard({required this.offer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    final IconData icon;
    final String kind;
    switch (offer.kind) {
      case OfferKind.discount:
        icon = Icons.percent_rounded;
        kind = l10n.offer_kind_discount;
        break;
      case OfferKind.package:
        icon = Icons.inventory_2_outlined;
        kind = l10n.offer_kind_package;
        break;
      case OfferKind.subscription:
        icon = Icons.workspace_premium_outlined;
        kind = l10n.offer_kind_subscription;
        break;
    }

    final locale = Localizations.localeOf(context).toString();
    final validity = offer.validUntil == null
        ? null
        : '${l10n.valid_until} ${DateFormat.yMMMd(locale).format(offer.validUntil!)}';

    return LavelleCard(
      onTap: offer.kind == OfferKind.subscription ? onTap : null,
      padding: const EdgeInsets.all(14),
      borderColor: MyColors.goldAccent.withValues(alpha: 0.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          LavelleIconBadge(
            icon: icon,
            size: 42,
            filled: false,
            color: t.isDark ? MyColors.goldAccent : MyColors.warning700,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: MainText(
                        offer.title,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: t.text,
                      ),
                    ),
                    LavelleChip(label: kind, tone: LavelleTone.warning),
                  ],
                ),
                if (offer.description != null)
                  MainText(
                    offer.description!,
                    fontSize: 12.5,
                    color: t.subText,
                  ),
                if (validity != null)
                  MainText(
                    validity,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: t.subText,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
