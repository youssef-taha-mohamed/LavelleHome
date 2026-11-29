import 'package:intl/intl.dart';
import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../order/domain/order_config.dart';
import '../../../../order/presentation/order_formatters.dart';
import '../../../data/module/order_summary.dart';
import '../order_status.dart';

class MyOrderCard extends StatelessWidget {
  final OrderSummary order;
  final VoidCallback onTap;
  final VoidCallback onConfirmDelivery;

  const MyOrderCard({
    super.key,
    required this.order,
    required this.onTap,
    required this.onConfirmDelivery,
  });

  Color _statusColor(BuildContext context, OrderStatus status) {
    final t = LavelleTheme.of(context);
    switch (orderStatusTone(status)) {
      case LavelleTone.warning:
        return MyColors.goldAccent;
      case LavelleTone.success:
        return const Color(0xFF16A34A);
      case LavelleTone.danger:
        return const Color(0xFFDC2626);
      case LavelleTone.primary:
      case LavelleTone.neutral:
        return t.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final o = order;
    final locale = Localizations.localeOf(context).toString();
    final isActive = o.status.bucket == OrdersBucket.active;
    final needsAction = o.status.needsCustomerAction;
    final estimated =
        kPriceIsEstimate && o.status.bucket != OrdersBucket.completed;
    final statusColor = _statusColor(context, o.status);
    final headerEndColor = Color.lerp(statusColor, Colors.black, 0.22)!;

    return LavelleCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      borderColor: needsAction
          ? MyColors.goldAccent.withValues(alpha: 0.7)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. غلاف موجي متدرج حسب الحالة + شعار متداخل + السعر
          SizedBox(
            height: 108,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 78,
                  child: ClipPath(
                    clipper: _OrderWaveClipper(),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                          colors: [statusColor, headerEndColor],
                        ),
                      ),
                      child: Stack(
                        children: [
                          PositionedDirectional(
                            end: -18,
                            top: -20,
                            child: Container(
                              width: 78,
                              height: 78,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            start: 70,
                            bottom: 12,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 11, 14, 20),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [
                                Expanded(
                                  child: Row(
                                    spacing: 7,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.22,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          orderStatusIcon(o.status),
                                          size: 13.5,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Expanded(
                                        child: MainText(
                                          orderStatusLabel(context, o.status),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.20),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.25,
                                      ),
                                    ),
                                  ),
                                  child: MainText(
                                    '#${o.reference}',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // شعار المغسلة الدائري المتداخل على الموجة
                PositionedDirectional(
                  start: 14,
                  bottom: 0,
                  child: _Avatar(
                    name: o.laundryName,
                    url: o.laundryLogoUrl,
                    ringColor: statusColor,
                  ),
                ),

                // السعر البارز على الطرف المقابل
                PositionedDirectional(
                  end: 14,
                  bottom: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MainText(
                        estimated ? l10n.estimated_total : l10n.order_total,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: t.subText,
                      ),
                      MainText(
                        '${formatMoney(o.total)} ${l10n.currency_egp}',
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: t.accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. اسم المغسلة والتاريخ
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                MainText(
                  o.laundryName,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  spacing: 5,
                  children: [
                    Icon(Icons.schedule_rounded, size: 13, color: t.subText),
                    Expanded(
                      child: MainText(
                        DateFormat.yMMMd(locale).add_jm().format(o.createdAt),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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

          // 3. مسار مراحل الطلب (للنشطة فقط)
          if (isActive)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: _OrderJourneyStepper(
                progress: orderProgress(o.status),
                color: statusColor,
              ),
            ),

          const SizedBox(height: 14),

          // 4. فاصل تذكرة بقصّات جانبية
          _TicketNotchDivider(
            notchColor: Theme.of(context).scaffoldBackgroundColor,
            lineColor: t.border,
          ),

          // 5. أنواع الخدمة + عدد القطع + زر التفاصيل
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    if (o.kinds.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          for (final k in o.kinds)
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: t.accent.withValues(alpha: 0.09),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: t.accent.withValues(alpha: 0.16),
                                ),
                              ),
                              child: Icon(
                                orderKindIcon(k),
                                size: 15,
                                color: t.accent,
                              ),
                            ),
                        ],
                      ),
                    Expanded(
                      child: MainText(
                        '${l10n.items_label}: ${o.itemCount}',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: t.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [statusColor, headerEndColor],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.28),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

                // 6. بانر تأكيد الاستلام
                if (needsAction)
                  Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      10,
                      10,
                      10,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [
                          MyColors.goldAccent.withValues(alpha: 0.14),
                          MyColors.goldAccent.withValues(alpha: 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: MyColors.goldAccent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      spacing: 10,
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: MyColors.goldAccent.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_outlined,
                            size: 16,
                            color: MyColors.goldAccent,
                          ),
                        ),
                        Expanded(
                          child: MainText(
                            l10n.confirm_delivery_prompt,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: t.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        LavelleButton(
                          title: l10n.confirm_delivery,
                          expand: false,
                          height: 36,
                          onTap: onConfirmDelivery,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderJourneyStepper extends StatelessWidget {
  final double progress;
  final Color color;

  const _OrderJourneyStepper({required this.progress, required this.color});

  static const _icons = [
    Icons.receipt_long_rounded,
    Icons.local_shipping_outlined,
    Icons.local_laundry_service_outlined,
    Icons.where_to_vote_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final activeStep = (progress * (_icons.length - 1)).round().clamp(
      0,
      _icons.length - 1,
    );

    return Row(
      children: [
        for (var i = 0; i < _icons.length; i++) ...[
          _StepNode(
            icon: _icons[i],
            done: i < activeStep,
            current: i == activeStep,
            color: color,
          ),
          if (i < _icons.length - 1)
            Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: i < activeStep
                      ? color
                      : color.withValues(alpha: 0.15),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _StepNode extends StatelessWidget {
  final IconData icon;
  final bool done;
  final bool current;
  final Color color;

  const _StepNode({
    required this.icon,
    required this.done,
    required this.current,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final active = done || current;
    return Container(
      width: current ? 30 : 26,
      height: current ? 30 : 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? color : color.withValues(alpha: 0.10),
        boxShadow: current
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Icon(
        done ? Icons.check_rounded : icon,
        size: current ? 15 : 13,
        color: active ? Colors.white : color.withValues(alpha: 0.55),
      ),
    );
  }
}

class _OrderWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 14);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height + 2,
      size.width * 0.52,
      size.height - 10,
    );
    path.quadraticBezierTo(
      size.width * 0.80,
      size.height - 22,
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

class _TicketNotchDivider extends StatelessWidget {
  final Color notchColor;
  final Color lineColor;

  const _TicketNotchDivider({
    required this.notchColor,
    required this.lineColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 16,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 16,
            decoration: BoxDecoration(
              color: notchColor,
              borderRadius: const BorderRadiusDirectional.horizontal(
                end: Radius.circular(8),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: SizedBox(
                height: 1,
                width: double.infinity,
                child: CustomPaint(
                  painter: _DashedLinePainter(
                    color: lineColor.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 8,
            height: 16,
            decoration: BoxDecoration(
              color: notchColor,
              borderRadius: const BorderRadiusDirectional.horizontal(
                start: Radius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final String? url;
  final Color ringColor;

  const _Avatar({required this.name, this.url, required this.ringColor});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final initial = name.trim().isEmpty ? '?' : name.trim().substring(0, 1);

    Widget fallback() => DecoratedBox(
      decoration: const BoxDecoration(gradient: LavelleGradients.primary),
      child: Center(
        child: MainText(
          initial.toUpperCase(),
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: t.card,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: ringColor.withValues(alpha: 0.20),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: SizedBox(
          width: 48,
          height: 48,
          child: url == null
              ? fallback()
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback(),
                ),
        ),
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
