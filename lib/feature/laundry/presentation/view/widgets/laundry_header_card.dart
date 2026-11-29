import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../data/module/laundry_model.dart';
import 'lundry_card.dart';

class LaundryHeaderCard extends StatelessWidget {
  final Laundry laundry;
  final String? description;

  const LaundryHeaderCard({super.key, required this.laundry, this.description});

  Color _serviceColor(LaundryServiceType type, Color accent) {
    switch (type) {
      case LaundryServiceType.washing:
        return accent;
      case LaundryServiceType.ironing:
        return const Color(0xFFEA580C);
      case LaundryServiceType.dryCleaning:
        return const Color(0xFF6366F1);
      case LaundryServiceType.carpet:
        return const Color(0xFF0D9488);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final l = laundry;
    final chip = laundryStatusChip(context, l.status);
    const cardRadius = BorderRadius.vertical(
      top: Radius.circular(32),
      bottom: Radius.circular(24),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // جسم البطاقة الرئيسي مع تدرج لوني خفيف وفقاعات
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: cardRadius,
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [t.card, Color.lerp(t.card, t.accent, 0.03)!],
              ),
              border: Border.all(color: t.accent.withValues(alpha: 0.16)),
              boxShadow: [
                BoxShadow(
                  color: t.shadow,
                  blurRadius: 26,
                  spreadRadius: -4,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: [
                // فقاعات زخرفية ناعمة في الخلفية
                PositionedDirectional(
                  top: -26,
                  end: -20,
                  child: Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.accent.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 44,
                  end: 58,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.accent.withValues(alpha: 0.06),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // صف علوي غير متماثل: مساحة الشعار المتداخل + التقييم والحالة
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(width: 84),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Wrap(
                                alignment: WrapAlignment.end,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 7,
                                runSpacing: 6,
                                children: [
                                  if (l.rating != null)
                                    LavelleRatingBadge(
                                      rating: l.rating!,
                                      count: l.ratingCount,
                                    ),
                                  ?chip,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // اسم المغسلة بخط عريض وواضح
                      MainText(
                        l.name,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: t.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      // الوصف مع شريط لوني عمودي أنيق
                      if (description != null) ...[
                        const SizedBox(height: 10),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 10,
                            children: [
                              Container(
                                width: 3.5,
                                decoration: BoxDecoration(
                                  gradient: LavelleGradients.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              Expanded(
                                child: MainText(
                                  description!,
                                  fontSize: 13,
                                  color: t.subText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // كبسولات Bento للمنطقة والمسافة
                      if (l.area != null || l.distanceKm != null) ...[
                        const SizedBox(height: 14),
                        Row(
                          spacing: 10,
                          children: [
                            if (l.area != null)
                              Expanded(
                                child: _InfoPod(
                                  icon: Icons.location_on_rounded,
                                  text: l.area!,
                                  color: t.accent,
                                ),
                              ),
                            if (l.distanceKm != null)
                              Expanded(
                                child: _InfoPod(
                                  icon: Icons.near_me_rounded,
                                  text:
                                      '${l.distanceKm!.toStringAsFixed(1)} ${l10n.unit_km}',
                                  color: const Color(0xFF0D9488),
                                ),
                              ),
                          ],
                        ),
                      ],

                      // تخصصات المغسلة بألوانها المميزة
                      if (l.services.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: [
                            for (final s in l.services)
                              Builder(
                                builder: (context) {
                                  final c = _serviceColor(s, t.accent);
                                  return Container(
                                    padding:
                                        const EdgeInsetsDirectional.fromSTEB(
                                          6,
                                          5,
                                          10,
                                          5,
                                        ),
                                    decoration: BoxDecoration(
                                      color: c.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: c.withValues(alpha: 0.20),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      spacing: 6,
                                      children: [
                                        Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: c.withValues(alpha: 0.16),
                                          ),
                                          child: Icon(
                                            s.icon,
                                            size: 12.5,
                                            color: c,
                                          ),
                                        ),
                                        MainText(
                                          laundryServiceLabel(context, s),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: c,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ميدالية الشعار العائمة التي تكسر الإطار العلوي للبطاقة
        PositionedDirectional(
          top: 0,
          start: 16,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: t.card,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: t.accent.withValues(alpha: 0.26),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: LaundryLogo(
              name: l.name,
              url: l.logoUrl,
              size: 68,
              radius: 34,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoPod extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoPod({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        spacing: 8,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: color),
          ),
          Expanded(
            child: MainText(
              text,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: t.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
