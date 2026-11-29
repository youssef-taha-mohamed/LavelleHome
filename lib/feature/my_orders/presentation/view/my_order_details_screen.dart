import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../address/domain/entities/address.dart';
import '../../../address/presentation/widgets/address_labels.dart';
import '../../../laundry/presentation/view/laundry_details_screen.dart';
import '../../../order/domain/order_config.dart';
import '../../../order/presentation/order_formatters.dart';
import '../../data/module/my_order_details.dart';
import '../../data/module/order_summary.dart';
import '../../domain/repository/order_details_repository.dart';
import '../cubits/details/order_details_cubit.dart';
import 'order_status.dart';
import 'widgets/order_breakdown.dart';

/// يفتح تفاصيل طلب. [order] هو الملخص من القائمة ليظهر الهيدر فوراً.
Future<void> openOrderDetails(
  BuildContext context, {
  required OrderSummary order,
}) {
  return Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
  );
}

class OrderDetailsScreen extends StatelessWidget {
  final OrderSummary order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderDetailsCubit(
        const MockOrderDetailsRepository(),
        order.id,
        preview: order,
      )..load(),
      child: const _DetailsView(),
    );
  }
}

void _comingSoon(BuildContext context, String step) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$step — next step')));
}

class _DetailsView extends StatelessWidget {
  const _DetailsView();

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;

    return BlocBuilder<OrderDetailsCubit, OrderDetailsState>(
      builder: (context, state) {
        final summary = state.summary;

        return Scaffold(
          bottomNavigationBar: summary == null
              ? null
              : _ActionBar(summary: summary, details: state.details),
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
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: const _BackButton(),
                      ),
                      const SizedBox(height: 14),
                      MainText(
                        l10n.order_details,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 26),
                      if (summary != null)
                        _StatusCard(summary: summary, details: state.details),
                      const SizedBox(height: 18),
                      _Body(state: state),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
// بطاقة الحالة
// ═════════════════════════════════════════════════════════════

class _StatusCard extends StatelessWidget {
  final OrderSummary summary;
  final OrderDetails? details;

  const _StatusCard({required this.summary, this.details});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final s = summary.status;
    final isActive = s.bucket == OrdersBucket.active;
    final tone = orderStatusTone(s);
    final locale = Localizations.localeOf(context).toString();

    final Color toneColor;
    switch (tone) {
      case LavelleTone.success:
        toneColor = MyColors.success;
        break;
      case LavelleTone.danger:
        toneColor = MyColors.error;
        break;
      case LavelleTone.warning:
        toneColor = MyColors.goldAccent;
        break;
      default:
        toneColor = t.accent;
    }

    return LavelleCard(
      borderColor: toneColor.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 14,
            children: [
              LavelleIconBadge(
                icon: orderStatusIcon(s),
                size: 52,
                filled: false,
                color: toneColor,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    MainText(
                      orderStatusLabel(context, s),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: t.text,
                    ),
                    MainText(
                      DateFormat.yMMMd(
                        locale,
                      ).add_jm().format(summary.createdAt),
                      fontSize: 12.5,
                      color: t.subText,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isActive)
            Container(
              height: 6,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: t.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: orderProgress(s).clamp(0.04, 1.0),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LavelleGradients.primary,
                    ),
                  ),
                ),
              ),
            ),
          if (s == OrderStatus.cancelled)
            MainText(
              details?.cancelReason ?? l10n.order_cancelled_info,
              fontSize: 13,
              color: t.subText,
            ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// المحتوى حسب الحالة
// ═════════════════════════════════════════════════════════════

class _Body extends StatelessWidget {
  final OrderDetailsState state;

  const _Body({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderDetailsCubit>();

    switch (state.status) {
      case LavelleViewStatus.loading:
        return const LavelleSkeletonList(itemCount: 2);
      case LavelleViewStatus.error:
        return LavelleErrorView(onRetry: cubit.load);
      case LavelleViewStatus.noConnection:
        return LavelleErrorView(onRetry: cubit.load, isNoConnection: true);
      case LavelleViewStatus.empty:
      case LavelleViewStatus.success:
        return _DetailsContent(details: state.details!);
    }
  }
}

class _DetailsContent extends StatelessWidget {
  final OrderDetails details;

  const _DetailsContent({required this.details});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = details.summary;
    final isActive = s.status.bucket == OrdersBucket.active;
    final showCancel = s.canCancel && isActive && !s.status.needsCustomerAction;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        _LaundryRow(summary: s),
        if (details.driver != null && isActive)
          _DriverCard(driver: details.driver!),
        LavelleSectionHeader(title: l10n.order_items_title),
        OrderLineGroups(lines: details.lines),
        OrderTotals(
          subtotal: details.subtotal,
          discount: details.discount,
          deliveryFee: details.deliveryFee,
          total: s.total,
          // التقدير ينتهي بالاكتمال
          isEstimate: kPriceIsEstimate && s.status != OrderStatus.completed,
        ),
        _AddressCard(
          address: details.pickupAddress,
          phone: details.contactPhone,
        ),
        _InfoCard(summary: s),
        if (showCancel)
          Center(
            child: TextButton(
              // TODO(خطوة 13): افتح نافذة تأكيد الإلغاء
              onPressed: () => _comingSoon(context, 'Step 13 · Cancel order'),
              child: MainText(
                l10n.cancel_order,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}

class _LaundryRow extends StatelessWidget {
  final OrderSummary summary;

  const _LaundryRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final initial = summary.laundryName.trim().isEmpty
        ? '?'
        : summary.laundryName.trim().substring(0, 1);

    return LavelleCard(
      padding: const EdgeInsets.all(12),
      // دخول لتفاصيل المغسلة (مثلاً لإعادة الطلب منها)
      onTap: () => openLaundryDetails(context, id: summary.laundryId),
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
            child: MainText(
              summary.laundryName,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: t.text,
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: t.subText),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  final DriverInfo driver;

  const _DriverCard({required this.driver});

  Future<void> _call(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failText = context.l10n.cannot_make_call;
    final ok = await launchUrl(Uri(scheme: 'tel', path: driver.phone));
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failText)));
  }

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return LavelleCard(
      child: Row(
        spacing: 12,
        children: [
          const LavelleIconBadge(icon: Icons.local_shipping_outlined, size: 44),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                MainText(l10n.delivery_worker, fontSize: 12, color: t.subText),
                MainText(
                  driver.name,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                ),
              ],
            ),
          ),
          Material(
            color: MyColors.success.withValues(alpha: 0.12),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: l10n.call_driver,
              onPressed: () => _call(context),
              icon: const Icon(Icons.call_rounded, color: MyColors.success),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final AddressData address;
  final String? phone;

  const _AddressCard({required this.address, this.phone});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return LavelleCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          MainText(
            l10n.pickup_address,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: t.subText,
          ),
          Row(
            spacing: 12,
            children: [
              LavelleIconBadge(
                icon: addressAreaIcon(address.area),
                size: 42,
                filled: false,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    MainText(
                      addressAreaLabel(context, address.area),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: t.text,
                    ),
                    MainText(
                      address.formatted,
                      fontSize: 13,
                      color: t.subText,
                      textDirection: address.area == AddressArea.madinaty
                          ? TextDirection.ltr
                          : Directionality.of(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (phone != null)
            Row(
              spacing: 8,
              children: [
                Icon(Icons.phone_outlined, size: 18, color: t.subText),
                MainText(
                  '${l10n.contact_phone}: ',
                  fontSize: 12.5,
                  color: t.subText,
                ),
                MainText(
                  phone!,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: t.text,
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final OrderSummary summary;

  const _InfoCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();

    Widget row(String label, Widget value) => Row(
      children: [
        Expanded(child: MainText(label, fontSize: 13, color: t.subText)),
        value,
      ],
    );

    return LavelleCard(
      child: Column(
        spacing: 12,
        children: [
          row(
            l10n.order_number,
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final text = l10n.copied;
                await Clipboard.setData(ClipboardData(text: summary.reference));
                messenger.showSnackBar(SnackBar(content: Text(text)));
              },
              child: Row(
                spacing: 6,
                children: [
                  MainText(
                    '#${summary.reference}',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                  ),
                  Icon(Icons.copy_rounded, size: 16, color: t.accent),
                ],
              ),
            ),
          ),
          row(
            l10n.order_date,
            MainText(
              DateFormat.yMMMd(locale).add_jm().format(summary.createdAt),
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: t.text,
            ),
          ),
          row(
            l10n.order_kind_title,
            Wrap(
              spacing: 6,
              children: [
                for (final k in summary.kinds)
                  LavelleChip(
                    label: orderKindLabel(context, k),
                    icon: orderKindIcon(k),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// الإجراء الرئيسي في الشريط السفلي حسب حالة الطلب
// ═════════════════════════════════════════════════════════════

class _ActionBar extends StatelessWidget {
  final OrderSummary summary;
  final OrderDetails? details;

  const _ActionBar({required this.summary, required this.details});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final s = summary.status;

    String? label;
    IconData? icon;
    LavelleButtonVariant variant = LavelleButtonVariant.primary;
    VoidCallback? onTap;

    if (s.needsCustomerAction) {
      label = l10n.confirm_delivery;
      icon = Icons.where_to_vote_outlined;
      // TODO(خطوة 14): افتح تأكيد الاستلام
      onTap = () => _comingSoon(context, 'Step 14 · Delivery confirmation');
    } else if (s.bucket == OrdersBucket.active) {
      label = l10n.track_order;
      icon = Icons.timeline_rounded;
      // TODO(خطوة 13): افتح تتبع الطلب
      onTap = () => _comingSoon(context, 'Step 13 · Order tracking');
    } else if (s == OrderStatus.completed &&
        details != null &&
        !details!.isRated) {
      label = l10n.rate_laundry;
      icon = Icons.star_rounded;
      variant = LavelleButtonVariant.gold;
      // TODO(خطوة 15): افتح التقييم
      onTap = () => _comingSoon(context, 'Step 15 · Rating');
    }

    if (label == null) return const SizedBox.shrink();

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
          child: LavelleButton(
            title: label,
            icon: icon,
            variant: variant,
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}
