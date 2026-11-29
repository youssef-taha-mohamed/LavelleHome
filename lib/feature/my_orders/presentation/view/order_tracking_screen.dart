import 'dart:async';
import 'package:intl/intl.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../data/module/order_summary.dart';
import '../../data/module/order_tracking.dart';
import '../../domain/repository/order_tracking_repository.dart';
import '../cubits/tracking/order_tracking_cubit.dart';
import 'order_status.dart';
import 'widgets/cancel_order_sheet.dart';
import 'widgets/driver_card.dart';

/// يفتح تتبع الطلب. [order] ملخص جاهز ليظهر المحتوى فوراً.
Future<void> openOrderTracking(
  BuildContext context, {
  required OrderSummary order,
}) {
  return Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order)),
  );
}

class OrderTrackingScreen extends StatelessWidget {
  final OrderSummary order;

  const OrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderTrackingCubit(
        const MockOrderTrackingRepository(),
        order.id,
        preview: order,
      )..load(),
      child: const _TrackingView(),
    );
  }
}

void _comingSoon(BuildContext context, String step) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$step — next step')));
}

class _TrackingView extends StatefulWidget {
  const _TrackingView();

  @override
  State<_TrackingView> createState() => _TrackingViewState();
}

class _TrackingViewState extends State<_TrackingView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // تحديث الحالة تلقائياً كل 30 ثانية (بدون GPS أو اتصال لحظي مؤكد من الـ backend)
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      final cubit = context.read<OrderTrackingCubit>();
      final s = cubit.state.summary?.status;
      if (s == null || s.bucket == OrdersBucket.active) {
        cubit.load(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;

    return BlocBuilder<OrderTrackingCubit, OrderTrackingState>(
      builder: (context, state) {
        final summary = state.summary;

        return Scaffold(
          bottomNavigationBar:
              summary != null && summary.status.needsCustomerAction
              ? _ConfirmBar(summary: summary)
              : null,
          body: RefreshIndicator(
            edgeOffset: topInset + 60,
            onRefresh: () =>
                context.read<OrderTrackingCubit>().load(silent: true),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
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
                          l10n.track_order,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        if (summary != null) ...[
                          const SizedBox(height: 6),
                          MainText(
                            '${summary.laundryName} · #${summary.reference}',
                            fontSize: 13.5,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ],
                        const SizedBox(height: 26),
                        if (summary != null) _CurrentCard(summary: summary),
                        const SizedBox(height: 18),
                        _Body(state: state),
                      ],
                    ),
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
// الحالة الحالية + الخطوة التالية + تعليمات
// ═════════════════════════════════════════════════════════════

/// الخطوة التالية المعروفة (null لو لا توجد: مكتمل/ملغي)
OrderStatus? _nextOf(OrderStatus s) {
  if (s.bucket != OrdersBucket.active) return null;
  final lifecycle = OrderStatus.values
      .where((x) => x != OrderStatus.cancelled)
      .toList();
  final i = lifecycle.indexOf(s);
  return i + 1 < lifecycle.length ? lifecycle[i + 1] : null;
}

/// تعليمات مهمة للعميل حسب الحالة (لا نعرض إلا ما هو مؤكد)
String? _hintFor(BuildContext context, OrderSummary o) {
  final l10n = context.l10n;
  switch (o.status) {
    case OrderStatus.waitingForDriver:
      return o.canCancel ? l10n.tracking_hint_cancel_window : null;
    case OrderStatus.driverArriving:
      return l10n.tracking_hint_driver_arriving;
    case OrderStatus.driverReturning:
      return l10n.tracking_hint_driver_returning;
    case OrderStatus.delivered:
      return l10n.tracking_hint_delivered;
    default:
      return null;
  }
}

class _CurrentCard extends StatelessWidget {
  final OrderSummary summary;

  const _CurrentCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final s = summary.status;
    final next = _nextOf(s);
    final hint = _hintFor(context, summary);

    return LavelleCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 14,
            children: [
              LavelleIconBadge(icon: orderStatusIcon(s), size: 50),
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
                    if (next != null)
                      MainText(
                        s.needsCustomerAction
                            ? l10n.tracking_awaiting_you
                            : '${l10n.tracking_next_step}: ${orderStatusLabel(context, next)}',
                        fontSize: 12.5,
                        color: t.subText,
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (hint != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                spacing: 10,
                children: [
                  Icon(Icons.info_outline_rounded, size: 20, color: t.accent),
                  Expanded(
                    child: MainText(hint, fontSize: 12.5, color: t.text),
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
// المحتوى حسب الحالة
// ═════════════════════════════════════════════════════════════

class _Body extends StatelessWidget {
  final OrderTrackingState state;

  const _Body({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderTrackingCubit>();

    switch (state.status) {
      case LavelleViewStatus.loading:
        return const LavelleSkeletonList(itemCount: 2);
      case LavelleViewStatus.error:
        return LavelleErrorView(onRetry: cubit.load);
      case LavelleViewStatus.noConnection:
        return LavelleErrorView(onRetry: cubit.load, isNoConnection: true);
      case LavelleViewStatus.empty:
      case LavelleViewStatus.success:
        return _TrackingContent(tracking: state.tracking!);
    }
  }
}

class _TrackingContent extends StatelessWidget {
  final OrderTracking tracking;

  const _TrackingContent({required this.tracking});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = LavelleTheme.of(context);
    final s = tracking.summary;
    final isActive = s.status.bucket == OrdersBucket.active;
    final showCancel = s.canCancel && isActive && !s.status.needsCustomerAction;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        if (tracking.driver != null && isActive)
          DriverCard(driver: tracking.driver!),
        LavelleCard(child: _Timeline(stages: _buildStages(tracking))),
        if (isActive)
          MainText(
            l10n.tracking_auto_refresh,
            fontSize: 12,
            color: t.subText,
            textAlign: TextAlign.center,
          ),
        if (showCancel)
          Center(
            child: TextButton(
              onPressed: () => cancelOrderFlow(context, s),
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

// ═════════════════════════════════════════════════════════════
// الـ Timeline
// ═════════════════════════════════════════════════════════════

enum _StageState { done, current, upcoming, cancelled }

class _Stage {
  final OrderStatus status;
  final _StageState state;
  final DateTime? at;

  const _Stage(this.status, this.state, this.at);
}

/// الملغي: نعرض ما حدث فعلاً ثم "ملغي". غيره: دورة الحياة كاملة
/// (المنتهية، الحالية، القادمة). المراحل بلا حدث لا يظهر لها وقت.
List<_Stage> _buildStages(OrderTracking tracking) {
  final status = tracking.summary.status;
  final times = {for (final e in tracking.events) e.status: e.at};

  if (status == OrderStatus.cancelled) {
    final events = [...tracking.events]..sort((a, b) => a.at.compareTo(b.at));
    return [
      for (final e in events)
        _Stage(
          e.status,
          e.status == OrderStatus.cancelled
              ? _StageState.cancelled
              : _StageState.done,
          e.at,
        ),
    ];
  }

  final lifecycle = OrderStatus.values
      .where((s) => s != OrderStatus.cancelled)
      .toList();
  final current = lifecycle.indexOf(status);

  return [
    for (var i = 0; i < lifecycle.length; i++)
      _Stage(
        lifecycle[i],
        i < current || status == OrderStatus.completed
            ? _StageState.done
            : (i == current ? _StageState.current : _StageState.upcoming),
        times[lifecycle[i]],
      ),
  ];
}

class _Timeline extends StatelessWidget {
  final List<_Stage> stages;

  const _Timeline({required this.stages});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < stages.length; i++)
          _StageTile(stage: stages[i], isLast: i == stages.length - 1),
      ],
    );
  }
}

class _StageTile extends StatelessWidget {
  final _Stage stage;
  final bool isLast;

  const _StageTile({required this.stage, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final state = stage.state;

    final lineColor = state == _StageState.done
        ? t.accent.withValues(alpha: 0.5)
        : t.subText.withValues(alpha: 0.2);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                _Dot(stage: stage),
                if (!isLast)
                  Expanded(child: Container(width: 2, color: lineColor)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  MainText(
                    orderStatusLabel(context, stage.status),
                    fontSize: state == _StageState.current ? 15 : 14,
                    fontWeight: state == _StageState.current
                        ? FontWeight.w800
                        : (state == _StageState.upcoming
                              ? FontWeight.w500
                              : FontWeight.w600),
                    color: switch (state) {
                      _StageState.current => t.accent,
                      _StageState.upcoming => t.subText,
                      _StageState.cancelled => MyColors.error,
                      _StageState.done => t.text,
                    },
                  ),
                  if (stage.at != null)
                    MainText(
                      DateFormat.MMMd(locale).add_jm().format(stage.at!),
                      fontSize: 12,
                      color: t.subText,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final _Stage stage;

  const _Dot({required this.stage});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    switch (stage.state) {
      case _StageState.done:
        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(shape: BoxShape.circle, color: t.accent),
          child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
        );
      case _StageState.current:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LavelleGradients.primary,
            boxShadow: [
              BoxShadow(
                color: t.accent.withValues(alpha: 0.35),
                blurRadius: 12,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Icon(
            orderStatusIcon(stage.status),
            size: 17,
            color: Colors.white,
          ),
        );
      case _StageState.upcoming:
        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: t.subText.withValues(alpha: 0.35),
              width: 2,
            ),
          ),
        );
      case _StageState.cancelled:
        return Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: MyColors.error,
          ),
          child: const Icon(Icons.close_rounded, size: 16, color: Colors.white),
        );
    }
  }
}

// ═════════════════════════════════════════════════════════════
// تأكيد الاستلام (عند التسليم)
// ═════════════════════════════════════════════════════════════

class _ConfirmBar extends StatelessWidget {
  final OrderSummary summary;

  const _ConfirmBar({required this.summary});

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
            icon: Icons.where_to_vote_outlined,
            // TODO(خطوة 14): افتح تأكيد الاستلام
            onTap: () =>
                _comingSoon(context, 'Step 14 · Delivery confirmation'),
          ),
        ),
      ),
    );
  }
}
