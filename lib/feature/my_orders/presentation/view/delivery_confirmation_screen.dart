import '../../../../shared/widgets/shared_widgets.dart';
import '../../../botttom_nav_bar/provider/nav_bar.dart';
import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../../order/domain/order_config.dart';
import '../../../order/presentation/order_formatters.dart';
import '../../data/module/my_order_details.dart';
import '../../data/module/order_summary.dart';
import '../../domain/repository/order_actions_repository.dart';
import '../../domain/repository/order_details_repository.dart';
import '../cubits/details/order_details_cubit.dart';
import 'widgets/order_breakdown.dart';

/// يفتح شاشة تأكيد الاستلام. لا يُكمَل الطلب إلا بضغط العميل على "تأكيد الاستلام".
Future<void> openDeliveryConfirmation(
  BuildContext context, {
  required OrderSummary order,
  OrderActionsRepository repository = const MockOrderActionsRepository(),
}) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          DeliveryConfirmationScreen(order: order, repository: repository),
    ),
  );
}

class DeliveryConfirmationScreen extends StatelessWidget {
  final OrderSummary order;
  final OrderActionsRepository repository;

  const DeliveryConfirmationScreen({
    super.key,
    required this.order,
    this.repository = const MockOrderActionsRepository(),
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderDetailsCubit(
        const MockOrderDetailsRepository(),
        order.id,
        preview: order,
      )..load(),
      child: _ConfirmView(order: order, repository: repository),
    );
  }
}

enum _Phase { review, confirming, done }

class _ConfirmView extends StatefulWidget {
  final OrderSummary order;
  final OrderActionsRepository repository;

  const _ConfirmView({required this.order, required this.repository});

  @override
  State<_ConfirmView> createState() => _ConfirmViewState();
}

class _ConfirmViewState extends State<_ConfirmView> {
  _Phase _phase = _Phase.review;
  String? _error;

  Future<void> _confirm() async {
    final l10n = context.l10n;
    final failedText = l10n.confirm_failed;
    final offlineText = l10n.no_connection_title;

    setState(() {
      _phase = _Phase.confirming;
      _error = null;
    });

    try {
      await widget.repository.confirmDelivery(widget.order.id);
      if (mounted) setState(() => _phase = _Phase.done);
    } on NoConnectionException {
      _fail(offlineText);
    } catch (_) {
      _fail(failedText);
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _phase = _Phase.review;
      _error = message;
    });
  }

  /// العودة لتبويب "طلباتي" (وهو يحدّث نفسه عند الظهور)
  void _backToOrders() {
    final nav = context.read<NavigationProvider>();
    Navigator.of(context).popUntil((route) => route.isFirst);
    nav.changeIndex(NavTab.orders);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;
    final done = _phase == _Phase.done;

    return PopScope(
      canPop: _phase != _Phase.confirming,
      child: BlocBuilder<OrderDetailsCubit, OrderDetailsState>(
        builder: (context, state) {
          final loading = state.status == LavelleViewStatus.loading;

          return Scaffold(
            bottomNavigationBar: done
                ? null
                : _ConfirmBar(
                    isDimmed: loading,
                    isLoading: _phase == _Phase.confirming,
                    onConfirm: _confirm,
                  ),
            body: SingleChildScrollView(
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: LavelleHeroBackground(
                      height: topInset + (done ? 120 : 175),
                      showBubbles: false,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, topInset + 8, 16, 28),
                    child: done
                        ? _CompletedView(
                            order: widget.order,
                            onBack: _backToOrders,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: const _BackButton(),
                              ),
                              const SizedBox(height: 14),
                              MainText(
                                l10n.confirm_delivery,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 6),
                              MainText(
                                '${widget.order.laundryName} · #${widget.order.reference}',
                                fontSize: 13.5,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                              const SizedBox(height: 26),
                              _PromptCard(error: _error),
                              const SizedBox(height: 18),
                              _ReviewBody(state: state),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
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
// السؤال + مراجعة الطلب + الدفع
// ═════════════════════════════════════════════════════════════

class _PromptCard extends StatelessWidget {
  final String? error;

  const _PromptCard({this.error});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return LavelleCard(
      borderColor: error != null ? MyColors.error.withValues(alpha: 0.6) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 14,
            children: [
              const LavelleIconBadge(
                icon: Icons.where_to_vote_outlined,
                size: 50,
              ),
              Expanded(
                child: MainText(
                  l10n.confirm_delivery_question,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                ),
              ),
            ],
          ),
          MainText(l10n.confirm_delivery_note, fontSize: 13, color: t.subText),
          if (error != null)
            Row(
              spacing: 8,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 18,
                  color: MyColors.error,
                ),
                Expanded(
                  child: MainText(
                    error!,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: MyColors.error,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ReviewBody extends StatelessWidget {
  final OrderDetailsState state;

  const _ReviewBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderDetailsCubit>();
    final l10n = context.l10n;

    switch (state.status) {
      case LavelleViewStatus.loading:
        return const LavelleSkeletonList(itemCount: 2);
      case LavelleViewStatus.error:
        return LavelleErrorView(onRetry: cubit.load);
      case LavelleViewStatus.noConnection:
        return LavelleErrorView(onRetry: cubit.load, isNoConnection: true);
      case LavelleViewStatus.empty:
      case LavelleViewStatus.success:
        final d = state.details!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            LavelleSectionHeader(title: l10n.order_items_title),
            OrderLineGroups(lines: d.lines),
            OrderTotals(
              subtotal: d.subtotal,
              discount: d.discount,
              deliveryFee: d.deliveryFee,
              total: d.summary.total,
              isEstimate: kPriceIsEstimate,
            ),
            if (d.paymentStatus != null)
              _PaymentCard(status: d.paymentStatus!, total: d.summary.total),
          ],
        );
    }
  }
}

/// معلومة عن حالة الدفع فقط (تفاصيل الدفع وطريقته مؤجلة)
class _PaymentCard extends StatelessWidget {
  final PaymentStatus status;
  final double total;

  const _PaymentCard({required this.status, required this.total});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final pending = status == PaymentStatus.pending;

    return LavelleCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              const LavelleIconBadge(
                icon: Icons.payments_outlined,
                size: 42,
                filled: false,
              ),
              Expanded(
                child: MainText(
                  l10n.payment_section,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                ),
              ),
              LavelleChip(
                label: pending
                    ? l10n.payment_status_pending
                    : l10n.payment_status_paid,
                tone: pending ? LavelleTone.warning : LavelleTone.success,
              ),
            ],
          ),
          if (pending) ...[
            Row(
              children: [
                Expanded(
                  child: MainText(
                    l10n.amount_due,
                    fontSize: 13,
                    color: t.subText,
                  ),
                ),
                MainText(
                  '${formatMoney(total)} ${l10n.currency_egp}',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.accent,
                ),
              ],
            ),
            MainText(
              l10n.payment_pending_hint,
              fontSize: 12.5,
              color: t.subText,
            ),
          ],
        ],
      ),
    );
  }
}

class _ConfirmBar extends StatelessWidget {
  final bool isDimmed;
  final bool isLoading;
  final VoidCallback onConfirm;

  const _ConfirmBar({
    required this.isDimmed,
    required this.isLoading,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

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
            title: l10n.confirm_delivery,
            icon: Icons.check_rounded,
            isDimmed: isDimmed,
            isLoading: isLoading,
            onTap: () {
              if (!isDimmed) onConfirm();
            },
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// اكتمال الطلب
// ═════════════════════════════════════════════════════════════

class _CompletedView extends StatelessWidget {
  final OrderSummary order;
  final VoidCallback onBack;

  const _CompletedView({required this.order, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 56),
        LavelleCard(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
          child: Column(
            spacing: 14,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MyColors.success.withValues(alpha: 0.12),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 54,
                  color: MyColors.success,
                ),
              ),
              MainText(
                l10n.order_completed_title,
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: t.text,
                textAlign: TextAlign.center,
              ),
              MainText(
                l10n.order_completed_message,
                fontSize: 13.5,
                color: t.subText,
                textAlign: TextAlign.center,
              ),
              MainText(
                '${order.laundryName} · #${order.reference}',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: t.subText,
              ),
              const SizedBox(height: 8),
              LavelleButton(
                title: l10n.rate_laundry,
                icon: Icons.star_rounded,
                variant: LavelleButtonVariant.gold,
                // TODO(خطوة 15): افتح التقييم لهذا الطلب
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Step 15 · Rating — next step')),
                ),
              ),
              LavelleButton(
                title: l10n.back_to_orders,
                variant: LavelleButtonVariant.secondary,
                height: 50,
                onTap: onBack,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
