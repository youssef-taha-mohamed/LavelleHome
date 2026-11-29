import '../../../../shared/widgets/shared_widgets.dart';
import '../../../botttom_nav_bar/provider/nav_bar.dart';
import '../../data/module/order_summary.dart';
import '../../domain/repository/orders_repository.dart';
import '../cubits/order/orders_cubit.dart';
import 'my_order_details_screen.dart';
import 'widgets/order_card.dart';

/// تبويب "طلباتي". للضيف: شاشة دعوة لتسجيل الدخول.
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isGuestUser) {
      return SafeArea(
        child: LavelleGuestGate(
          icon: Icons.receipt_long_outlined,
          message: context.l10n.guest_orders_message,
        ),
      );
    }

    return BlocProvider(
      create: (_) => OrdersCubit(const MockOrdersRepository())..load(),
      child: const _OrdersView(),
    );
  }
}

void _comingSoon(BuildContext context, String step) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$step — next step')));
}

class _OrdersView extends StatefulWidget {
  const _OrdersView();

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  late final NavigationProvider _nav;
  int _lastIndex = NavTab.home;

  @override
  void initState() {
    super.initState();
    _nav = context.read<NavigationProvider>();
    _lastIndex = _nav.currentIndex;
    _nav.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _nav.removeListener(_onTabChanged);
    super.dispose();
  }

  /// عند العودة لتبويب طلباتي نحدّث القائمة بصمت (الحالات تتغير باستمرار)
  void _onTabChanged() {
    final index = _nav.currentIndex;
    if (index == NavTab.orders && _lastIndex != NavTab.orders && mounted) {
      context.read<OrdersCubit>().load(silent: true);
    }
    _lastIndex = index;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: RefreshIndicator(
        edgeOffset: topInset + 60,
        onRefresh: () => cubit.load(silent: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LavelleHeroBackground(
                  height: topInset + 170,
                  showBubbles: false,
                ),
              ),
              BlocConsumer<OrdersCubit, OrdersState>(
                // الشارة على تبويب طلباتي = عدد الطلبات النشطة
                listenWhen: (a, b) => a.activeCount != b.activeCount,
                listener: (context, state) => context
                    .read<NavigationProvider>()
                    .setActiveOrdersCount(state.activeCount),
                builder: (context, state) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(8, topInset + 16, 8, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MainText(
                          l10n.nav_my_orders,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 22),
                        _BucketTabs(state: state),
                        const SizedBox(height: 18),
                        _OrdersBody(state: state),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// تبويبات: نشطة / مكتملة / ملغية
// ═════════════════════════════════════════════════════════════

class _BucketTabs extends StatelessWidget {
  final OrdersState state;

  const _BucketTabs({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<OrdersCubit>();
    final loaded = state.status == LavelleViewStatus.success;

    final tabs = <(OrdersBucket, String)>[
      (OrdersBucket.active, l10n.orders_tab_active),
      (OrdersBucket.completed, l10n.orders_tab_completed),
      (OrdersBucket.cancelled, l10n.orders_tab_cancelled),
    ];

    return LavelleCard(
      padding: const EdgeInsets.all(6),
      radius: LavelleRadius.lg,
      child: Row(
        spacing: 6,
        children: [
          for (final tab in tabs)
            Expanded(
              child: _Segment(
                label: tab.$2,
                count: loaded ? state.countOf(tab.$1) : null,
                selected: state.bucket == tab.$1,
                onTap: () => cubit.selectBucket(tab.$1),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final radius = BorderRadius.circular(LavelleRadius.md);
    final fg = selected ? Colors.white : t.text;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: selected ? LavelleGradients.primary : null,
        boxShadow: selected
            ? [
                BoxShadow(
                  color: t.accent.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: MainText(
                      label,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
                if (count != null && count! > 0)
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.25)
                          : t.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: MainText(
                      '$count',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : t.accent,
                      textAlign: TextAlign.center,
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

// ═════════════════════════════════════════════════════════════
// المحتوى حسب الحالة
// ═════════════════════════════════════════════════════════════

class _OrdersBody extends StatelessWidget {
  final OrdersState state;

  const _OrdersBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();

    final Widget body;
    switch (state.status) {
      case LavelleViewStatus.loading:
        body = const LavelleSkeletonList(itemCount: 3);
        break;
      case LavelleViewStatus.error:
        body = LavelleErrorView(onRetry: cubit.load);
        break;
      case LavelleViewStatus.noConnection:
        body = LavelleErrorView(onRetry: cubit.load, isNoConnection: true);
        break;
      case LavelleViewStatus.empty:
      case LavelleViewStatus.success:
        final list = state.visible;
        if (list.isEmpty) {
          body = _EmptyBucket(bucket: state.bucket);
        } else {
          body = Column(
            spacing: 12,
            children: [
              for (final o in list)
                MyOrderCard(
                  order: o,
                  onTap: () async {
                    await openOrderDetails(context, order: o);
                    // الحالة قد تتغير (إلغاء، تأكيد...) فنحدّث القائمة عند العودة
                    if (context.mounted) cubit.load(silent: true);
                  },
                  // TODO(خطوة 14): افتح تأكيد الاستلام للطلب o.id
                  onConfirmDelivery: () =>
                      _comingSoon(context, 'Step 14 · Delivery confirmation'),
                ),
            ],
          );
        }
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(
        key: ValueKey<String>('${state.status.name}-${state.bucket.name}'),
        child: body,
      ),
    );
  }
}

class _EmptyBucket extends StatelessWidget {
  final OrdersBucket bucket;

  const _EmptyBucket({required this.bucket});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    switch (bucket) {
      case OrdersBucket.active:
        return LavelleStateView(
          icon: Icons.receipt_long_outlined,
          title: l10n.orders_empty_active_title,
          message: l10n.orders_empty_active_message,
          actionLabel: l10n.start_new_order,
          onAction: () =>
              context.read<NavigationProvider>().changeIndex(NavTab.home),
        );
      case OrdersBucket.completed:
        return LavelleStateView(
          icon: Icons.check_circle_outline_rounded,
          title: l10n.orders_empty_completed_title,
        );
      case OrdersBucket.cancelled:
        return LavelleStateView(
          icon: Icons.cancel_outlined,
          title: l10n.orders_empty_cancelled_title,
        );
    }
  }
}
