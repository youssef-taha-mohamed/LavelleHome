import 'dart:ui' show ImageFilter;
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../laundry/data/laundry_details.dart';
import '../../../laundry/data/module/laundry_model.dart';
import '../../../laundry/presentation/view/widgets/laundry_details_section.dart';
import '../../../location/presentation/cubit/location_cubit.dart';
import '../../domain/order_config.dart';
import '../cubit/order_draft_cubit.dart';
import '../order_formatters.dart';
import 'widgets/measure_sheet.dart';
import 'order_summary_screen.dart';

/// يبدأ طلباً من المغسلة (يهيّئ المسودة) ثم يفتح شاشة اختيار الخدمات.
/// [details] هي التفاصيل المحمّلة بالفعل من شاشة تفاصيل المغسلة.
Future<void> openServiceSelection(
  BuildContext context, {
  required LaundryDetails details,
}) {
  context.read<OrderDraftCubit>().start(
    laundryId: details.summary.id,
    laundryName: details.summary.name,
    deliveryFee: details.deliveryFee,
  );
  return Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ServiceSelectionScreen(details: details)),
  );
}

enum _SelectionMode { quick, detailed }

Color _serviceColor(LaundryServiceType? type, Color accent) {
  switch (type) {
    case LaundryServiceType.washing:
      return accent;
    case LaundryServiceType.ironing:
      return const Color(0xFFEA580C);
    case LaundryServiceType.dryCleaning:
      return const Color(0xFF6366F1);
    case LaundryServiceType.carpet:
      return const Color(0xFF0D9488);
    case null:
      return accent;
  }
}

class ServiceSelectionScreen extends StatefulWidget {
  final LaundryDetails details;

  const ServiceSelectionScreen({super.key, required this.details});

  @override
  State<ServiceSelectionScreen> createState() => _ServiceSelectionScreenState();
}

class _ServiceSelectionScreenState extends State<ServiceSelectionScreen> {
  _SelectionMode _mode = _SelectionMode.quick;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;
    final groups = widget.details.serviceGroups;

    return Scaffold(
      bottomNavigationBar: groups.isEmpty
          ? null
          : _SummaryBar(mode: _mode, details: widget.details),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LavelleHeroBackground(
                height: topInset + 185,
                showBubbles: false,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(8, topInset + 8, 8, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: const _BackButton(),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MainText(
                          l10n.select_services,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 4),
                        MainText(
                          '${l10n.ordering_from} ${widget.details.summary.name}',
                          fontSize: 13.5,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (groups.isEmpty)
                    LavelleStateView(
                      icon: Icons.local_laundry_service_outlined,
                      title: l10n.services_not_listed,
                    )
                  else ...[
                    _ModeSwitcher(
                      mode: _mode,
                      onChanged: (m) => setState(() => _mode = m),
                    ),
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: _mode == _SelectionMode.quick
                          ? _QuickServiceSection(
                              key: const ValueKey('quick_mode'),
                              groups: groups,
                            )
                          : Column(
                              key: const ValueKey('detailed_mode'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 14,
                              children: [
                                if (kPriceIsEstimate)
                                  NoticeBanner(
                                    icon: Icons.info_outline_rounded,
                                    text: l10n.price_estimate_note,
                                    color: LavelleTheme.of(context).accent,
                                  ),
                                _ServiceSections(groups: groups),
                              ],
                            ),
                    ),
                  ],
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

// ═════════════════════════════════════════════════════════════
// مبدّل نمط الطلب: طلب سريع (تحديد الخدمة فقط) / تفصيل القطع
// ═════════════════════════════════════════════════════════════

class _ModeSwitcher extends StatelessWidget {
  final _SelectionMode mode;
  final ValueChanged<_SelectionMode> onChanged;

  const _ModeSwitcher({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final radius = BorderRadius.circular(24);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: radius,
            color: t.card.withValues(alpha: 0.85),
            border: Border.all(color: Colors.white.withValues(alpha: 0.80)),
            boxShadow: [
              BoxShadow(
                color: t.shadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            spacing: 6,
            children: [
              Expanded(
                child: _ModeTab(
                  icon: Icons.flash_on_rounded,
                  label: l10n.order_mode_quick,
                  selected: mode == _SelectionMode.quick,
                  onTap: () => onChanged(_SelectionMode.quick),
                ),
              ),
              Expanded(
                child: _ModeTab(
                  icon: Icons.checklist_rounded,
                  label: l10n.order_mode_detailed,
                  selected: mode == _SelectionMode.detailed,
                  onTap: () => onChanged(_SelectionMode.detailed),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final radius = BorderRadius.circular(20);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: selected ? LavelleGradients.primary : null,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: MyColors.primaryColor.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : t.subText,
              ),
              Flexible(
                child: MainText(
                  label,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  color: selected ? Colors.white : t.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// الخيار الأول: الطلب السريع (تحديد الخدمات فقط وإرسال ريكوست)
// ═════════════════════════════════════════════════════════════

class _QuickServiceSection extends StatelessWidget {
  final List<ServiceGroup> groups;

  const _QuickServiceSection({super.key, required this.groups});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final stageRadius = BorderRadius.circular(28);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        NoticeBanner(
          icon: Icons.flash_on_rounded,
          text: l10n.quick_order_hint,
          color: t.accent,
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: stageRadius,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                t.accent.withValues(alpha: 0.12),
                const Color(0xFF6366F1).withValues(alpha: 0.06),
                const Color(0xFF0D9488).withValues(alpha: 0.10),
              ],
            ),
            border: Border.all(color: t.accent.withValues(alpha: 0.14)),
          ),
          child: Stack(
            children: [
              // هالات لونية خلف البطاقات لتفعيل الزجاج الضبابي بوضوح
              PositionedDirectional(
                top: -30,
                start: -24,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.accent.withValues(alpha: 0.18),
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: -36,
                end: -18,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0D9488).withValues(alpha: 0.16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  spacing: 12,
                  children: [
                    for (var i = 0; i < groups.length; i += 2)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            Expanded(
                              child: _QuickServiceTile(group: groups[i]),
                            ),
                            Expanded(
                              child: i + 1 < groups.length
                                  ? _QuickServiceTile(group: groups[i + 1])
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickServiceTile extends StatelessWidget {
  final ServiceGroup group;

  const _QuickServiceTile({required this.group});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final selected = context.select<OrderDraftCubit, bool>(
      (c) => c.state.quickGroupIds.contains(group.id),
    );
    final color = _serviceColor(group.type, t.accent);
    final icon = group.type?.icon ?? Icons.local_laundry_service_rounded;
    final radius = BorderRadius.circular(32);

    return AnimatedScale(
      scale: selected ? 1.02 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: AnimatedSlide(
        offset: selected ? const Offset(0, -0.03) : Offset.zero,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: selected
                    ? color.withValues(alpha: 0.34)
                    : color.withValues(alpha: 0.12),
                blurRadius: selected ? 20 : 14,
                spreadRadius: -3,
                offset: Offset(0, selected ? 8 : 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: radius,
                onTap: () =>
                    context.read<OrderDraftCubit>().toggleQuickGroup(group.id),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: selected
                          ? LinearGradient(
                              begin: AlignmentDirectional.topStart,
                              end: AlignmentDirectional.bottomEnd,
                              colors: [
                                color,
                                Color.lerp(color, Colors.black, 0.22)!,
                              ],
                            )
                          : LinearGradient(
                              begin: AlignmentDirectional.topStart,
                              end: AlignmentDirectional.bottomEnd,
                              colors: [
                                Colors.white.withValues(alpha: 0.76),
                                t.card.withValues(alpha: 0.52),
                              ],
                            ),
                      border: Border.all(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.45)
                            : Colors.white.withValues(alpha: 0.88),
                        width: selected ? 1.5 : 1.3,
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // أيقونة مائية كبيرة في الخلفية
                        PositionedDirectional(
                          end: -14,
                          bottom: -18,
                          child: Transform.rotate(
                            angle: -0.24,
                            child: Icon(
                              icon,
                              size: 74,
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.14)
                                  : color.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        // فقاعة زخرفية علوية
                        PositionedDirectional(
                          top: 4,
                          start: 4,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.30)
                                  : color.withValues(alpha: 0.20),
                            ),
                          ),
                        ),
                        // زر التحديد في الزاوية العلوية
                        PositionedDirectional(
                          top: -2,
                          end: -2,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? Colors.white
                                  : color.withValues(alpha: 0.12),
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.70),
                              ),
                            ),
                            child: Icon(
                              selected ? Icons.check_rounded : Icons.add_rounded,
                              size: 14,
                              color: color,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            // ميدالية مزدوجة الهالة
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: selected
                                    ? Colors.white.withValues(alpha: 0.22)
                                    : color.withValues(alpha: 0.10),
                              ),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: selected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.85),
                                  boxShadow: [
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.20),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Icon(icon, size: 24, color: color),
                              ),
                            ),
                            MainText(
                              group.name,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: selected ? Colors.white : t.text,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? Colors.white.withValues(alpha: 0.22)
                                    : color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: MainText(
                                '${group.items.length} ${l10n.items_label}',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : color,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// الخيار الثاني: مجموعة خدمة + أصنافها بالتفصيل
// ═════════════════════════════════════════════════════════════

class _GroupCard extends StatelessWidget {
  final ServiceGroup group;

  const _GroupCard({required this.group});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final color = _serviceColor(group.type, t.accent);
    final icon = group.type?.icon ?? Icons.local_laundry_service_rounded;

    // عدد الأصناف المختارة من هذه المجموعة (للشارة بجوار الاسم)
    final selectedCount = context.select<OrderDraftCubit, int>(
      (c) => c.state.lines.values.where((l) => l.groupId == group.id).length,
    );

    return LavelleCard(
      padding: EdgeInsets.zero,
      borderColor: color.withValues(alpha: 0.22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  color.withValues(alpha: 0.14),
                  color.withValues(alpha: 0.04),
                ],
              ),
              border: Border(
                bottom: BorderSide(color: color.withValues(alpha: 0.14)),
              ),
            ),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                  child: Icon(icon, size: 19, color: Colors.white),
                ),
                Expanded(
                  child: MainText(
                    group.name,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                  ),
                ),
                if (selectedCount > 0)
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                    ),
                    child: MainText(
                      '$selectedCount',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            child: Column(
              children: [
                if (group.hasFinishChoice) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: MainText(
                        context.l10n.finish_choice_hint,
                        fontSize: 12,
                        color: t.subText,
                      ),
                    ),
                  ),
                ],
                for (var i = 0; i < group.items.length; i++) ...[
                  if (i > 0 || group.hasFinishChoice)
                    Divider(height: 1, color: t.border.withValues(alpha: 0.6)),
                  _ItemRow(group: group, item: group.items[i], color: color),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final ServiceGroup group;
  final PriceItem item;
  final Color color;

  const _ItemRow({
    required this.group,
    required this.item,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    // قطع الخدمات التي فيها كي: تعليق أو تطبيق لكل قطعة
    if (group.hasFinishChoice && item.unit == PricingUnit.piece) {
      return _FinishItemRow(group: group, item: item, color: color);
    }

    final cubit = context.read<OrderDraftCubit>();
    final key = OrderDraftCubit.keyOf(group, item);
    final qty = context.select<OrderDraftCubit, double>(
      (c) => c.state.quantityOf(key),
    );
    final itemColor = item.color ?? color;

    void openMeasure() => showMeasureSheet(
      context,
      item: item,
      initial: qty,
      onSave: (v) => cubit.setQuantity(group, item, v),
    );

    final Widget control;
    if (item.unit == PricingUnit.piece) {
      control = qty == 0
          ? _AddButton(onTap: () => cubit.increment(group, item))
          : _Stepper(
              quantity: qty.round(),
              onIncrement: () => cubit.increment(group, item),
              onDecrement: () => cubit.decrement(group, item),
            );
    } else {
      control = qty == 0
          ? _AddButton(onTap: openMeasure)
          : _MeasureChip(
              label: quantityLabel(context, item.unit, qty),
              onTap: openMeasure,
            );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 10,
        children: [
          Container(
            width: 38,
            height: 38,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: itemColor.withValues(alpha: 0.12),
            ),
            child: item.imageUrl != null && item.imageUrl!.trim().isNotEmpty
                ? ClipOval(
                    child: Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        group.type?.icon ?? Icons.local_laundry_service_rounded,
                        size: 18,
                        color: itemColor,
                      ),
                    ),
                  )
                : Icon(
                    group.type?.icon ?? Icons.local_laundry_service_rounded,
                    size: 18,
                    color: itemColor,
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                MainText(
                  item.name,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: t.text,
                ),
                MainText(
                  '${formatMoney(item.price)} ${l10n.currency_egp} · ${pricingUnitLabel(context, item.unit)}',
                  fontSize: 12,
                  color: t.subText,
                ),
              ],
            ),
          ),
          control,
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// أزرار الكمية
// ═════════════════════════════════════════════════════════════

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LavelleGradients.primary,
        ),
        child: InkWell(
          onTap: onTap,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _Stepper({
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: t.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: quantity == 1
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            onTap: onDecrement,
            color: quantity == 1 ? MyColors.error : t.accent,
          ),
          SizedBox(
            width: 30,
            child: Center(
              child: MainText(
                '$quantity',
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: t.text,
              ),
            ),
          ),
          _StepBtn(
            icon: Icons.add_rounded,
            onTap: onIncrement,
            color: t.accent,
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _StepBtn({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(icon, size: 19, color: color),
      ),
    );
  }
}

class _MeasureChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _MeasureChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LavelleGradients.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            MainText(
              label,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
            Icon(
              Icons.edit_rounded,
              size: 14,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// الشريط السفلي: إرسال الطلب السريع أو مراجعة الطلب المفصّل
// ═════════════════════════════════════════════════════════════

class _SummaryBar extends StatelessWidget {
  final _SelectionMode mode;
  final LaundryDetails details;

  const _SummaryBar({required this.mode, required this.details});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return BlocBuilder<OrderDraftCubit, OrderDraftState>(
      builder: (context, draft) {
        final isQuick = mode == _SelectionMode.quick;
        final disabled = isQuick ? !draft.hasQuickSelection : draft.isEmpty;

        return Container(
          decoration: BoxDecoration(
            color: t.card,
            border: Border(top: BorderSide(color: t.border)),
            boxShadow: [
              BoxShadow(
                color: t.shadow,
                blurRadius: 24,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                spacing: 14,
                children: [
                  Expanded(
                    child: isQuick
                        ? (!draft.hasQuickSelection
                            ? MainText(
                                l10n.select_services_hint,
                                fontSize: 13,
                                color: t.subText,
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 2,
                                children: [
                                  MainText(
                                    l10n.order_mode_quick,
                                    fontSize: 11.5,
                                    color: t.subText,
                                  ),
                                  MainText(
                                    '${draft.quickGroupIds.length} ${l10n.services_and_prices}',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: t.accent,
                                  ),
                                ],
                              ))
                        : (draft.isEmpty
                            ? MainText(
                                l10n.select_services_hint,
                                fontSize: 13,
                                color: t.subText,
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 2,
                                children: [
                                  MainText(
                                    '${kPriceIsEstimate ? l10n.estimated_total : l10n.order_total} · ${l10n.items_label} ${draft.lineCount}',
                                    fontSize: 11.5,
                                    color: t.subText,
                                  ),
                                  MainText(
                                    '${formatMoney(draft.subtotal)} ${l10n.currency_egp}',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: t.accent,
                                  ),
                                ],
                              )),
                  ),
                  LavelleButton(
                    title: isQuick ? l10n.send_request : l10n.review_order,
                    icon: isQuick
                        ? Icons.send_rounded
                        : Icons.arrow_forward_rounded,
                    expand: false,
                    height: 50,
                    isDimmed: disabled,
                    onTap: () {
                      if (disabled) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.select_services_first)),
                        );
                        return;
                      }
                      if (isQuick) {
                        _showQuickRequestSheet(
                          context,
                          details: details,
                          selectedIds: draft.quickGroupIds,
                        );
                      } else {
                        openOrderSummary(context);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

Future<void> _showQuickRequestSheet(
  BuildContext context, {
  required LaundryDetails details,
  required Set<String> selectedIds,
}) {
  final l10n = context.l10n;
  final t = LavelleTheme.of(context);
  final selectedGroups = details.serviceGroups
      .where((g) => selectedIds.contains(g.id))
      .toList();
  final location = context.read<LocationCubit>().state.selected;
  final draftAddress = context.read<OrderDraftCubit>().state.pickupAddress;
  final addressLabel =
      draftAddress?.formatted ??
      location?.address?.formatted ??
      l10n.select_location;
  final notesCtrl = TextEditingController();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: t.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              MainText(
                l10n.send_request,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: t.text,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final g in selectedGroups)
                    Builder(
                      builder: (context) {
                        final c = _serviceColor(g.type, t.accent);
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: c.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: c.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              Icon(
                                g.type?.icon ??
                                    Icons.local_laundry_service_rounded,
                                size: 15,
                                color: c,
                              ),
                              MainText(
                                g.name,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: c,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: t.accent.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.border.withValues(alpha: 0.7)),
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(Icons.location_on_rounded, size: 18, color: t.accent),
                    Expanded(
                      child: MainText(
                        addressLabel,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: t.text,
                      ),
                    ),
                  ],
                ),
              ),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: l10n.order_notes_hint,
                  filled: true,
                  fillColor: t.accent.withValues(alpha: 0.04),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: t.border),
                  ),
                ),
              ),
              LavelleButton(
                title: l10n.send_request,
                icon: Icons.send_rounded,
                onTap: () {
                  context.read<OrderDraftCubit>().clear();
                  Navigator.of(sheetCtx).pop();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.request_sent_success)),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// ═════════════════════════════════════════════════════════════
// الأقسام: ملابس / سجاد (الطلب قد يضم النوعين معاً)
// ═════════════════════════════════════════════════════════════

/// يعرض كل خدمات المغسلة. لو فيها ملابس وسجاد معاً، تُقسَّم تحت عنوانين،
/// لأن النوع يحدد وسيلة الاستلام المناسبة. ويمكن للعميل اختيار النوعين في طلب واحد.
class _ServiceSections extends StatelessWidget {
  final List<ServiceGroup> groups;

  const _ServiceSections({required this.groups});

  @override
  Widget build(BuildContext context) {
    final kinds = OrderKind.values
        .where((k) => groups.any((g) => g.kind == k))
        .toList();
    final showHeaders = kinds.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        for (final k in kinds) ...[
          if (showHeaders) _KindHeader(kind: k),
          for (final g in groups)
            if (g.kind == k) _GroupCard(group: g),
        ],
      ],
    );
  }
}

class _KindHeader extends StatelessWidget {
  final OrderKind kind;

  const _KindHeader({required this.kind});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return Row(
      spacing: 10,
      children: [
        LavelleIconBadge(icon: orderKindIcon(kind), size: 34),
        MainText(
          orderKindLabel(context, kind),
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: t.accent,
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════
// قطعة بكي: تعليق أو تطبيق لكل قطعة
// ═════════════════════════════════════════════════════════════

class _FinishItemRow extends StatelessWidget {
  final ServiceGroup group;
  final PriceItem item;
  final Color color;

  const _FinishItemRow({
    required this.group,
    required this.item,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final def = item.defaultFinish;
    final order = def == GarmentFinish.folded
        ? const [GarmentFinish.folded, GarmentFinish.hanging]
        : const [GarmentFinish.hanging, GarmentFinish.folded];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              MainText(
                item.name,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: t.text,
              ),
              MainText(
                '${formatMoney(item.price)} ${l10n.currency_egp} · ${pricingUnitLabel(context, item.unit)}',
                fontSize: 12,
                color: t.subText,
              ),
            ],
          ),
          Row(
            spacing: 10,
            children: [
              for (final f in order)
                Expanded(
                  child: _FinishCounter(
                    group: group,
                    item: item,
                    finish: f,
                    isDefault: f == def,
                    color: color,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinishCounter extends StatelessWidget {
  final ServiceGroup group;
  final PriceItem item;
  final GarmentFinish finish;
  final bool isDefault;
  final Color color;

  const _FinishCounter({
    required this.group,
    required this.item,
    required this.finish,
    required this.isDefault,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final cubit = context.read<OrderDraftCubit>();
    final key = OrderDraftCubit.keyOf(group, item, finish);
    final qty = context.select<OrderDraftCubit, double>(
      (c) => c.state.quantityOf(key),
    );
    final active = qty > 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: active ? 0.12 : 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: active ? 0.5 : 0.18),
        ),
      ),
      child: Column(
        spacing: 8,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(garmentFinishIcon(finish), size: 18, color: color),
                MainText(
                  garmentFinishLabel(context, finish),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: t.text,
                ),
                if (isDefault)
                  MainText(
                    context.l10n.finish_default,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: t.subText,
                  ),
              ],
            ),
          ),
          qty == 0
              ? _AddButton(
                  onTap: () => cubit.increment(group, item, finish: finish),
                )
              : _Stepper(
                  quantity: qty.round(),
                  onIncrement: () =>
                      cubit.increment(group, item, finish: finish),
                  onDecrement: () =>
                      cubit.decrement(group, item, finish: finish),
                ),
        ],
      ),
    );
  }
}
