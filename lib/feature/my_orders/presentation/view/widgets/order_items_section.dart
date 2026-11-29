import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../order/domain/order_line.dart';
import '../../../../order/presentation/order_formatters.dart';

/// عرض عناصر الطلب مجمّعة حسب الخدمة بتصميم فاتورة/تذكرة منظمة
class OrderItemsSection extends StatelessWidget {
  final List<OrderLine> lines;

  const OrderItemsSection({super.key, required this.lines});

  @override
  Widget build(BuildContext context) {
    final byGroup = <String, List<OrderLine>>{};
    for (final l in lines) {
      byGroup.putIfAbsent(l.groupId, () => []).add(l);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final group in byGroup.values)
          _OrderGroupTicket(lines: group),
      ],
    );
  }
}

class _OrderGroupTicket extends StatelessWidget {
  final List<OrderLine> lines;

  const _OrderGroupTicket({required this.lines});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final first = lines.first;
    final groupTotal = lines.fold<double>(0, (sum, l) => sum + l.total);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.accent.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: t.shadow,
            blurRadius: 18,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // هيدر الخدمة مع إجمالي القسم وعدد القطع
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  t.accent.withValues(alpha: 0.10),
                  t.accent.withValues(alpha: 0.03),
                ],
              ),
            ),
            child: Row(
              spacing: 10,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.accent.withValues(alpha: 0.14),
                  ),
                  child: Icon(
                    orderKindIcon(first.kind),
                    size: 17,
                    color: t.accent,
                  ),
                ),
                Expanded(
                  child: Row(
                    spacing: 6,
                    children: [
                      Flexible(
                        child: MainText(
                          first.groupName,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: t.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: t.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: MainText(
                          '${lines.length}',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: t.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                MainText(
                  '${formatMoney(groupTotal)} ${l10n.currency_egp}',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: t.accent,
                ),
              ],
            ),
          ),

          // فاصل متقطع أنيق
          SizedBox(
            height: 1,
            width: double.infinity,
            child: CustomPaint(
              painter: _DashedLinePainter(
                color: t.border.withValues(alpha: 0.8),
              ),
            ),
          ),

          // قائمة العناصر
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                for (var i = 0; i < lines.length; i++) ...[
                  if (i > 0)
                    Divider(height: 1, color: t.border.withValues(alpha: 0.5)),
                  _OrderItemTile(line: lines[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  final OrderLine line;

  const _OrderItemTile({required this.line});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final isWhole = line.quantity % 1 == 0;
    final qtyBadge = isWhole
        ? '${line.quantity.toInt()}×'
        : quantityLabel(context, line.unit, line.quantity);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 11,
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 36),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.accent.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: t.accent.withValues(alpha: 0.16)),
            ),
            child: MainText(
              qtyBadge,
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: t.accent,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                MainText(
                  line.itemName,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: t.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    MainText(
                      '${formatMoney(line.unitPrice)} ${l10n.currency_egp}',
                      fontSize: 12,
                      color: t.subText,
                    ),
                    if (line.finish != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: t.accent.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4,
                          children: [
                            Icon(
                              garmentFinishIcon(line.finish!),
                              size: 12,
                              color: t.accent,
                            ),
                            MainText(
                              garmentFinishLabel(context, line.finish!),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: t.accent,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          MainText(
            '${formatMoney(line.total)} ${l10n.currency_egp}',
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: t.text,
          ),
        ],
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
