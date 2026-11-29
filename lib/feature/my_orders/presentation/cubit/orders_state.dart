part of 'orders_cubit.dart';

class OrdersState {
  final LavelleViewStatus status; // loading | success | error | noConnection
  final List<OrderSummary> orders;
  final OrdersBucket bucket;

  const OrdersState({
    this.status = LavelleViewStatus.loading,
    this.orders = const [],
    this.bucket = OrdersBucket.active,
  });

  List<OrderSummary> get visible =>
      orders.where((o) => o.status.bucket == bucket).toList();

  int countOf(OrdersBucket b) =>
      orders.where((o) => o.status.bucket == b).length;

  int get activeCount => countOf(OrdersBucket.active);

  OrdersState copyWith({
    LavelleViewStatus? status,
    List<OrderSummary>? orders,
    OrdersBucket? bucket,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      bucket: bucket ?? this.bucket,
    );
  }
}
