import '../../../laundry/data/laundry_details.dart';
import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../data/module/order_summary.dart';

abstract class OrdersRepository {
  /// طلبات العميل (الأحدث أولاً). تحتاج حساباً مسجلاً.
  Future<List<OrderSummary>> fetchOrders();
}

enum OrdersScenario { normal, empty, error, noConnection }

class MockOrdersRepository implements OrdersRepository {
  final OrdersScenario scenario;

  const MockOrdersRepository({this.scenario = OrdersScenario.normal});

  @override
  Future<List<OrderSummary>> fetchOrders() async {
    await Future.delayed(const Duration(milliseconds: 800));

    switch (scenario) {
      case OrdersScenario.error:
        throw Exception('mock server error');
      case OrdersScenario.noConnection:
        throw const NoConnectionException();
      case OrdersScenario.empty:
        return const [];
      case OrdersScenario.normal:
        break;
    }

    final now = DateTime.now();
    return [
      OrderSummary(
        id: 'o1',
        reference: 'LV-20481',
        laundryId: 'l1',
        laundryName: 'لافيل مدينتي',
        createdAt: now.subtract(const Duration(minutes: 20)),
        status: OrderStatus.waitingForDriver,
        total: 112,
        itemCount: 4,
        kinds: const [OrderKind.clothes],
        canCancel: true,
      ),
      OrderSummary(
        id: 'o2',
        reference: 'LV-20455',
        laundryId: 'l2',
        laundryName: 'مغسلة النور',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        status: OrderStatus.processing,
        total: 138,
        itemCount: 6,
        kinds: const [OrderKind.clothes],
      ),
      OrderSummary(
        id: 'o3',
        reference: 'LV-20398',
        laundryId: 'l1',
        laundryName: 'لافيل مدينتي',
        createdAt: now.subtract(const Duration(days: 3)),
        status: OrderStatus.delivered,
        total: 245,
        itemCount: 5,
        kinds: const [OrderKind.clothes, OrderKind.carpet],
      ),
      OrderSummary(
        id: 'o4',
        reference: 'LV-20310',
        laundryId: 'l3',
        laundryName: 'الأميرة للسجاد',
        createdAt: now.subtract(const Duration(days: 9)),
        status: OrderStatus.completed,
        total: 270,
        itemCount: 2,
        kinds: const [OrderKind.carpet],
      ),
      OrderSummary(
        id: 'o5',
        reference: 'LV-20277',
        laundryId: 'l4',
        laundryName: 'بريق الشروق',
        createdAt: now.subtract(const Duration(days: 14)),
        status: OrderStatus.completed,
        total: 96,
        itemCount: 5,
        kinds: const [OrderKind.clothes],
      ),
      OrderSummary(
        id: 'o6',
        reference: 'LV-20190',
        laundryId: 'l2',
        laundryName: 'مغسلة النور',
        createdAt: now.subtract(const Duration(days: 20)),
        status: OrderStatus.cancelled,
        total: 60,
        itemCount: 3,
        kinds: const [OrderKind.clothes],
      ),
    ];
  }
}
