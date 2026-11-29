import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../data/module/my_order_details.dart';
import '../../data/module/order_summary.dart';
import '../../data/module/order_tracking.dart';
import 'orders_repository.dart';

abstract class OrderTrackingRepository {
  Future<OrderTracking> fetchTracking(String id);
}

enum TrackingScenario { normal, error, noConnection }

class MockOrderTrackingRepository implements OrderTrackingRepository {
  final TrackingScenario scenario;

  const MockOrderTrackingRepository({this.scenario = TrackingScenario.normal});

  @override
  Future<OrderTracking> fetchTracking(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));

    switch (scenario) {
      case TrackingScenario.error:
        throw Exception('mock server error');
      case TrackingScenario.noConnection:
        throw const NoConnectionException();
      case TrackingScenario.normal:
        break;
    }

    final orders = await const MockOrdersRepository().fetchOrders();
    final summary = orders.firstWhere(
      (o) => o.id == id,
      orElse: () => throw Exception('not found'),
    );

    // سجل أحداث تجريبي: كل حالة حتى الحالية، أو حتى الإلغاء
    final lifecycle = OrderStatus.values
        .where((s) => s != OrderStatus.cancelled)
        .toList();
    final List<OrderStatus> reached = summary.status == OrderStatus.cancelled
        ? const [
            OrderStatus.submitted,
            OrderStatus.waitingForDriver,
            OrderStatus.cancelled,
          ]
        : lifecycle.sublist(0, lifecycle.indexOf(summary.status) + 1);

    final events = [
      for (var i = 0; i < reached.length; i++)
        TrackingEvent(
          status: reached[i],
          at: summary.createdAt.add(Duration(minutes: i * 18)),
        ),
    ];

    // المندوب يظهر من لحظة تعيينه فصاعداً
    final hasDriver = reached.contains(OrderStatus.driverAssigned);

    return OrderTracking(
      summary: summary,
      events: events,
      driver: hasDriver
          ? const DriverInfo(name: 'محمود أحمد', phone: '01000000000')
          : null,
    );
  }
}
