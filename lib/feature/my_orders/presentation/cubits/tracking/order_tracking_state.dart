part of 'order_tracking_cubit.dart';

class OrderTrackingState {
  final LavelleViewStatus status; // loading | success | error | noConnection
  final OrderTracking? tracking;
  final OrderSummary? preview;

  const OrderTrackingState({
    this.status = LavelleViewStatus.loading,
    this.tracking,
    this.preview,
  });

  OrderSummary? get summary => tracking?.summary ?? preview;
}
