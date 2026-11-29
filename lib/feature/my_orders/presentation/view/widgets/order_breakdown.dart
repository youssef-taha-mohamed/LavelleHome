import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../order/domain/order_line.dart';
import '../../../../order/presentation/order_formatters.dart';

/// الأسطر مجمّعة حسب الخدمة
class OrderLineGroups extends StatelessWidget {
  final List<OrderLine> lines;

  const OrderLineGroups({super.key, required this.lines});

  @override
  Widget build(BuildContext context) {
    final byGroup = <String, List<OrderLine>>{};
    for (final l in lines) {
      byGroup.putIfAbsent(l.groupId, () => []).add(l);
    }

    return Column(
      spacing: 12,
      children: [
        for (final group in byGroup.values)
          _GroupCard(name: group.first.groupName, lines: group),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  final String name;
  final List<OrderLine> lines;

  const _GroupCard({required this.name, required this.lines});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return LavelleCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MainText(
            name,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: t.accent,
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: t.border.withValues(alpha: 0.6)),
            _LineRow(line: lines[i]),
          ],
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  final OrderLine line;

  const _LineRow({required this.line});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    MainText(
                      line.itemName,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                    if (line.finish != null)
                      LavelleChip(
                        label: garmentFinishLabel(context, line.finish!),
                        icon: garmentFinishIcon(line.finish!),
                      ),
                  ],
                ),
                MainText(
                  '${formatMoney(line.unitPrice)} ${l10n.currency_egp} · ${quantityLabel(context, line.unit, line.quantity)}',
                  fontSize: 12.5,
                  color: t.subText,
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

/// المجموع الفرعي والخصم والتوصيل والإجمالي (الخصم والتوصيل يظهران إن وُجدا)
class OrderTotals extends StatelessWidget {
  final double subtotal;
  final double? discount;
  final double? deliveryFee;
  final double total;
  final bool isEstimate;

  const OrderTotals({
    super.key,
    required this.subtotal,
    this.discount,
    this.deliveryFee,
    required this.total,
    required this.isEstimate,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    String money(double v) => '${formatMoney(v)} ${l10n.currency_egp}';

    Widget row(String label, String value, {Color? valueColor}) => Row(
      children: [
        Expanded(child: MainText(label, fontSize: 13.5, color: t.subText)),
        MainText(
          value,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: valueColor ?? t.text,
        ),
      ],
    );

    return LavelleCard(
      child: Column(
        spacing: 12,
        children: [
          row(l10n.subtotal, money(subtotal)),
          if (discount != null)
            row(
              l10n.discount,
              '- ${money(discount!)}',
              valueColor: MyColors.success,
            ),
          if (deliveryFee != null) row(l10n.delivery_fee, money(deliveryFee!)),
          Divider(height: 1, color: t.border),
          Row(
            children: [
              Expanded(
                child: MainText(
                  isEstimate ? l10n.estimated_total : l10n.order_total,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                ),
              ),
              MainText(
                money(total),
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: t.accent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
