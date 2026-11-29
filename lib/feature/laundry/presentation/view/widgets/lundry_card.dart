import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../data/module/laundry_model.dart';

String laundryServiceLabel(BuildContext context, LaundryServiceType type) {
  final l10n = context.l10n;
  switch (type) {
    case LaundryServiceType.washing:
      return l10n.service_washing;
    case LaundryServiceType.ironing:
      return l10n.service_ironing;
    case LaundryServiceType.dryCleaning:
      return l10n.service_dry_cleaning;
    case LaundryServiceType.carpet:
      return l10n.service_carpet;
  }
}

class LaundryCard extends StatelessWidget {
  final Laundry laundry;
  final VoidCallback? onTap;
  final bool isGrid;

  const LaundryCard({
    super.key,
    required this.laundry,
    this.onTap,
    this.isGrid = false,
  });

  const LaundryCard.grid({
    super.key,
    required this.laundry,
    this.onTap,
  }) : isGrid = true;

  @override
  Widget build(BuildContext context) {
    return isGrid ? _buildGridCard(context) : _buildListCard(context);
  }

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

  Widget _buildGridCard(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final l = laundry;
    final statusChip = _statusChip(context);
    final shownServices = l.services.take(3).toList();
    final extra = l.services.length - shownServices.length;

    return LavelleCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // غلاف موجي علوي بفقاعات ناعمة + شعار دائري متداخل
          SizedBox(
            height: 92,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  bottom: 18,
                  child: ClipPath(
                    clipper: _WaveHeaderClipper(),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LavelleGradients.primary,
                      ),
                      child: Stack(
                        children: [
                          PositionedDirectional(
                            end: -16,
                            top: -18,
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            start: 38,
                            bottom: 14,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                          ),
                          if (l.rating != null)
                            PositionedDirectional(
                              top: 8,
                              end: 8,
                              child: LavelleRatingBadge(
                                rating: l.rating!,
                                count: l.ratingCount,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 12,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: t.card,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: t.shadow,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: LaundryLogo(
                      name: l.name,
                      url: l.logoUrl,
                      size: 50,
                      radius: 25,
                    ),
                  ),
                ),
                if (statusChip != null)
                  PositionedDirectional(
                    end: 10,
                    bottom: 0,
                    child: statusChip,
                  ),
              ],
            ),
          ),

          // تفاصيل المغسلة
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MainText(
                    l.name,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (l.area != null || l.distanceKm != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      spacing: 4,
                      children: [
                        Icon(
                          Icons.near_me_rounded,
                          size: 12.5,
                          color: t.accent,
                        ),
                        Expanded(
                          child: MainText(
                            [
                              if (l.area != null) l.area!,
                              if (l.distanceKm != null)
                                '${l.distanceKm!.toStringAsFixed(1)} ${l10n.unit_km}',
                            ].join(' · '),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: t.subText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  if (shownServices.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      spacing: 6,
                      children: [
                        for (final s in shownServices)
                          Builder(
                            builder: (context) {
                              final c = _serviceColor(s, t.accent);
                              return Tooltip(
                                message: laundryServiceLabel(context, s),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: c.withValues(alpha: 0.10),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: c.withValues(alpha: 0.24),
                                    ),
                                  ),
                                  child: Icon(s.icon, size: 14, color: c),
                                ),
                              );
                            },
                          ),
                        if (extra > 0)
                          Container(
                            height: 28,
                            padding: const EdgeInsets.symmetric(horizontal: 7),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: t.subText.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: MainText(
                              '+$extra',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: t.subText,
                            ),
                          ),
                      ],
                    ),
                  ],

                  const Spacer(),
                  const SizedBox(height: 10),
                  _DashedDivider(color: t.border),
                  const SizedBox(height: 9),

                  // شريط السعر السفلي بتصميم تذكرة أنيقة
                  Row(
                    children: [
                      Expanded(
                        child: l.startingPrice != null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  MainText(
                                    l10n.starting_from,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: t.subText,
                                  ),
                                  MainText(
                                    '${_fmt(l.startingPrice!)} ${l10n.currency_egp}',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: t.accent,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          gradient: LavelleGradients.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: Colors.white,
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
    );
  }

  Widget _buildListCard(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final l = laundry;
    final statusChip = _statusChip(context);
    final shownServices = l.services.take(3).toList();
    final extra = l.services.length - shownServices.length;

    return LavelleCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 12,
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: t.accent.withValues(alpha: 0.22),
                    width: 1.5,
                  ),
                ),
                child: LaundryLogo(
                  name: l.name,
                  url: l.logoUrl,
                  size: 60,
                  radius: 30,
                ),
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
                            l.name,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: t.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (l.rating != null)
                          LavelleRatingBadge(
                            rating: l.rating!,
                            count: l.ratingCount,
                          ),
                      ],
                    ),
                    if (l.area != null ||
                        l.distanceKm != null ||
                        statusChip != null)
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (l.area != null)
                            MainText(
                              l.area!,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: t.subText,
                            ),
                          if (l.distanceKm != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 4,
                              children: [
                                Icon(
                                  Icons.near_me_rounded,
                                  size: 13.5,
                                  color: t.accent,
                                ),
                                MainText(
                                  '${l.distanceKm!.toStringAsFixed(1)} ${l10n.unit_km}',
                                  fontSize: 12.5,
                                  color: t.subText,
                                ),
                              ],
                            ),
                          ?statusChip,
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),

          if (shownServices.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in shownServices)
                  _ServiceMiniChip(
                    icon: s.icon,
                    label: laundryServiceLabel(context, s),
                    color: _serviceColor(s, t.accent),
                  ),
                if (extra > 0)
                  _ServiceMiniChip(label: '+$extra', color: t.subText),
              ],
            ),

          _DashedDivider(color: t.border),

          Row(
            children: [
              if (l.startingPrice != null)
                MainText(
                  '${l10n.starting_from} ${_fmt(l.startingPrice!)} ${l10n.currency_egp}',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: t.accent,
                ),
              const Spacer(),
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  gradient: LavelleGradients.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  Widget? _statusChip(BuildContext context) =>
      laundryStatusChip(context, laundry.status);
}

/// unknown ← لا نعرض شيئاً (لا نخترع مواعيد)
Widget? laundryStatusChip(BuildContext context, LaundryStatus status) {
  final l10n = context.l10n;
  switch (status) {
    case LaundryStatus.open:
      return LavelleChip(
        label: l10n.status_open,
        tone: LavelleTone.success,
        icon: Icons.circle,
      );
    case LaundryStatus.closed:
      return LavelleChip(label: l10n.status_closed, tone: LavelleTone.danger);
    case LaundryStatus.unavailable:
      return LavelleChip(
        label: l10n.status_unavailable,
        tone: LavelleTone.warning,
        icon: Icons.pause_circle_outline_rounded,
      );
    case LaundryStatus.unknown:
      return null;
  }
}

class _ServiceMiniChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color color;

  const _ServiceMiniChip({this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null) Icon(icon, size: 12, color: color),
          MainText(
            label,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ],
      ),
    );
  }
}

class LaundryLogo extends StatelessWidget {
  final String name;
  final String? url;
  final double size;
  final double radius;

  const LaundryLogo({
    super.key,
    required this.name,
    this.url,
    this.size = 78,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: url == null
            ? _fallback()
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _fallback(),
              ),
      ),
    );
  }

  Widget _fallback() {
    final initial = name.trim().isEmpty ? '?' : name.trim().substring(0, 1);
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: LavelleGradients.primary),
      child: Center(
        child: MainText(
          initial.toUpperCase(),
          fontSize: size * 0.38,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _WaveHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 14);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height + 4,
      size.width * 0.52,
      size.height - 10,
    );
    path.quadraticBezierTo(
      size.width * 0.80,
      size.height - 24,
      size.width,
      size.height - 8,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _DashedDivider extends StatelessWidget {
  final Color color;

  const _DashedDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(
        painter: _DashedLinePainter(color: color.withValues(alpha: 0.7)),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dashWidth).clamp(0.0, size.width), y),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
