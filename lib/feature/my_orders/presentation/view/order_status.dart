import '../../../../shared/widgets/shared_widgets.dart';
import '../../data/module/order_summary.dart';

String orderStatusLabel(BuildContext context, OrderStatus status) {
  final l10n = context.l10n;
  switch (status) {
    case OrderStatus.submitted:
      return l10n.order_status_submitted;
    case OrderStatus.waitingForDriver:
      return l10n.order_status_waiting_driver;
    case OrderStatus.driverAssigned:
      return l10n.order_status_driver_assigned;
    case OrderStatus.driverArriving:
      return l10n.order_status_driver_arriving;
    case OrderStatus.receivedByLaundry:
      return l10n.order_status_received;
    case OrderStatus.processing:
      return l10n.order_status_processing;
    case OrderStatus.ready:
      return l10n.order_status_ready;
    case OrderStatus.preparingReturn:
      return l10n.order_status_preparing_return;
    case OrderStatus.driverReturning:
      return l10n.order_status_driver_returning;
    case OrderStatus.delivered:
      return l10n.order_status_delivered;
    case OrderStatus.completed:
      return l10n.order_status_completed;
    case OrderStatus.cancelled:
      return l10n.order_status_cancelled;
  }
}

LavelleTone orderStatusTone(OrderStatus status) {
  switch (status) {
    case OrderStatus.delivered:
      return LavelleTone.warning; // ينتظر تأكيد العميل
    case OrderStatus.completed:
      return LavelleTone.success;
    case OrderStatus.cancelled:
      return LavelleTone.danger;
    default:
      return LavelleTone.primary;
  }
}

IconData orderStatusIcon(OrderStatus status) {
  switch (status) {
    case OrderStatus.submitted:
      return Icons.send_rounded;
    case OrderStatus.waitingForDriver:
      return Icons.hourglass_top_rounded;
    case OrderStatus.driverAssigned:
    case OrderStatus.driverArriving:
    case OrderStatus.driverReturning:
      return Icons.local_shipping_outlined;
    case OrderStatus.receivedByLaundry:
      return Icons.storefront_outlined;
    case OrderStatus.processing:
      return Icons.local_laundry_service_outlined;
    case OrderStatus.ready:
    case OrderStatus.preparingReturn:
      return Icons.inventory_2_outlined;
    case OrderStatus.delivered:
      return Icons.where_to_vote_outlined;
    case OrderStatus.completed:
      return Icons.check_circle_outline_rounded;
    case OrderStatus.cancelled:
      return Icons.cancel_outlined;
  }
}

/// نسبة التقدّم 0..1 (للطلبات النشطة)، تعتمد على ترتيب الحالات في الـ enum.
double orderProgress(OrderStatus status) {
  if (status == OrderStatus.completed) return 1;
  if (status == OrderStatus.cancelled) return 0;
  const last = 9; // delivered
  return status.index.clamp(0, last) / last;
}
