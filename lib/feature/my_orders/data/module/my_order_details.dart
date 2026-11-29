import '../../../address/domain/entities/address.dart';
import '../../../order/domain/order_line.dart';
import 'order_summary.dart';

class DriverInfo {
  final String name;
  final String phone;

  const DriverInfo({required this.name, required this.phone});
}

class OrderDetails {
  final OrderSummary summary;
  final List<OrderLine> lines;
  final double subtotal;
  final double? discount;
  final double? deliveryFee;
  final AddressData pickupAddress;
  final String? contactPhone;
  final DriverInfo? driver;
  final String? cancelReason;
  final bool isRated;

  const OrderDetails({
    required this.summary,
    required this.lines,
    required this.subtotal,
    this.discount,
    this.deliveryFee,
    required this.pickupAddress,
    this.contactPhone,
    this.driver,
    this.cancelReason,
    this.isRated = false,
  });
}
