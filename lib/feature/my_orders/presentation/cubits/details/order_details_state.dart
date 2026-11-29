part of 'order_details_cubit.dart';

class OrderDetailsState {
  final LavelleViewStatus status; // loading | success | error | noConnection
  final OrderDetails? details;

  /// ملخص جاهز من القائمة لعرض الحالة فوراً أثناء التحميل
  final OrderSummary? preview;

  const OrderDetailsState({
    this.status = LavelleViewStatus.loading,
    this.details,
    this.preview,
  });

  OrderSummary? get summary => details?.summary ?? preview;
}
