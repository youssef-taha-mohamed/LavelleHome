import 'my_order_details.dart';
import 'order_summary.dart';

/// حدث في سجل الطلب: وصل الطلب لهذه الحالة في هذا الوقت
class TrackingEvent {
  final OrderStatus status;
  final DateTime at;

  const TrackingEvent({required this.status, required this.at});
}

/// بيانات التتبع: الملخص (الحالة الحالية) + سجل الأحداث + المندوب إن وُجد.
/// المراحل التي لا حدث لها لا يظهر لها وقت (لا نخترع توقيتات).
class OrderTracking {
  final OrderSummary summary;
  final List<TrackingEvent> events;
  final DriverInfo? driver;

  const OrderTracking({
    required this.summary,
    required this.events,
    this.driver,
  });
}
