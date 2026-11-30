import '../../../address/domain/entities/address.dart';
import '../../../laundry/data/laundry_details.dart';
import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../../order/domain/order_line.dart';
import '../../data/module/my_order_details.dart';
import 'orders_repository.dart';

abstract class OrderDetailsRepository {
  Future<OrderDetails> fetchDetails(String id);
}

enum OrderDetailsScenario { normal, error, noConnection }

/// بيانات تجريبية متسقة مع MockOrdersRepository (نفس المعرفات والإجماليات)
class MockOrderDetailsRepository implements OrderDetailsRepository {
  final OrderDetailsScenario scenario;

  const MockOrderDetailsRepository({
    this.scenario = OrderDetailsScenario.normal,
  });

  static OrderLine _line(
    String group,
    String groupName,
    String item,
    double price,
    double qty, {
    OrderKind kind = OrderKind.clothes,
    PricingUnit unit = PricingUnit.piece,
    GarmentFinish? finish,
  }) {
    return OrderLine(
      key: '$group|$item|${finish?.name ?? ''}',
      groupId: group,
      groupName: groupName,
      kind: kind,
      itemName: item,
      unit: unit,
      unitPrice: price,
      quantity: qty,
      finish: finish,
    );
  }

  static final _madinaty = AddressData(
    area: AddressArea.madinaty,
    group: '36',
    building: '12',
    apartment: '21',
  );

  static const _driver = DriverInfo(name: 'محمود أحمد', phone: '01000000000');

  @override
  Future<OrderDetails> fetchDetails(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));

    switch (scenario) {
      case OrderDetailsScenario.error:
        throw Exception('mock server error');
      case OrderDetailsScenario.noConnection:
        throw const NoConnectionException();
      case OrderDetailsScenario.normal:
        break;
    }

    final orders = await const MockOrdersRepository().fetchOrders();
    final summary = orders.firstWhere(
      (o) => o.id == id,
      orElse: () => throw Exception('not found'),
    );

    const washing = 'غسيل وكي';
    const ironing = 'كي فقط';
    const dry = 'تنظيف جاف';
    const carpet = 'تنظيف السجاد';

    switch (id) {
      case 'o1': // بانتظار مندوب: يمكن إلغاؤه
        return OrderDetails(
          summary: summary,
          lines: [
            _line(
              'washing',
              washing,
              'قميص',
              18,
              2,
              finish: GarmentFinish.hanging,
            ),
            _line(
              'washing',
              washing,
              'بنطلون',
              20,
              1,
              finish: GarmentFinish.hanging,
            ),
            _line(
              'washing',
              washing,
              'جلابية',
              16,
              1,
              finish: GarmentFinish.folded,
            ),
          ],
          subtotal: 72,
          deliveryFee: 30,
          pickupAddress: _madinaty,
          contactPhone: '01000000000',
        );
      case 'o2': // قيد التنفيذ: المندوب معيّن
        return OrderDetails(
          summary: summary,
          lines: [
            _line(
              'washing',
              washing,
              'قميص',
              18,
              3,
              finish: GarmentFinish.folded,
            ),
            _line(
              'washing',
              washing,
              'جاكيت',
              25,
              2,
              finish: GarmentFinish.hanging,
            ),
          ],
          subtotal: 104,
          deliveryFee: 30,
          pickupAddress: _madinaty,
          contactPhone: '01000000000',
          driver: _driver,
        );
      case 'o3': // سُلِّم، بانتظار تأكيد العميل (ملابس + سجاد)
        return OrderDetails(
          summary: summary,
          lines: [
            _line(
              'ironing',
              ironing,
              'جاكيت',
              12,
              1,
              finish: GarmentFinish.hanging,
            ),
            _line(
              'carpet',
              carpet,
              'سجاد عادي',
              45,
              4,
              kind: OrderKind.carpet,
              unit: PricingUnit.squareMeter,
            ),
          ],
          subtotal: 205,
          deliveryFee: 30,
          pickupAddress: _madinaty,
          contactPhone: '01000000000',
          driver: _driver,
        );
      case 'o4': // مكتمل ولم يُقيَّم
        return OrderDetails(
          summary: summary,
          lines: [
            _line(
              'carpet',
              carpet,
              'سجاد فاخر',
              70,
              3.5,
              kind: OrderKind.carpet,
              unit: PricingUnit.squareMeter,
            ),
          ],
          subtotal: 245,
          deliveryFee: 30,
          pickupAddress: _madinaty,
          contactPhone: '01000000000',
          paymentStatus: PaymentStatus.pending,
        );
      case 'o5': // مكتمل ومُقيَّم، فيه خصم
        return OrderDetails(
          summary: summary,
          lines: [
            _line('dry', dry, 'بدلة', 90, 1, finish: GarmentFinish.hanging),
          ],
          subtotal: 90,
          discount: 10,
          deliveryFee: 30,
          pickupAddress: _madinaty,
          contactPhone: '01000000000',
          paymentStatus: PaymentStatus.paid,
          isRated: true,
        );
      default: // o6: ملغي
        return OrderDetails(
          summary: summary,
          lines: [
            _line(
              'ironing',
              ironing,
              'قميص',
              8,
              2,
              finish: GarmentFinish.folded,
            ),
            _line(
              'ironing',
              ironing,
              'جلابية',
              12,
              1,
              finish: GarmentFinish.folded,
            ),
          ],
          subtotal: 28,
          deliveryFee: 30,
          pickupAddress: _madinaty,
          contactPhone: '01000000000',
          paymentStatus: PaymentStatus.paid,
          cancelReason: 'تم الإلغاء بناءً على طلبك',
        );
    }
  }
}
