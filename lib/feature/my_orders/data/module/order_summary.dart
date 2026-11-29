
import '../../../laundry/data/laundry_details.dart';

/// حالات الطلب. القائمة مبدئية مأخوذة من الـ brief، وتُستبدل/تُعيَّن على الحالات
/// الفعلية من الـ backend عند توفرها (لا نخترع انتقالات جديدة).
enum OrderStatus {
  submitted, // تم إرسال الطلب
  waitingForDriver, // في انتظار مندوب
  driverAssigned, // تم تعيين المندوب
  driverArriving, // المندوب في الطريق للاستلام
  receivedByLaundry, // استلمت المغسلة الطلب
  processing, // قيد التنفيذ
  ready, // الطلب جاهز
  preparingReturn, // يجهَّز للتسليم
  driverReturning, // المندوب في الطريق بالطلب
  delivered, // سُلِّم، بانتظار تأكيد العميل
  completed, // مكتمل
  cancelled, // ملغي
}

enum OrdersBucket { active, completed, cancelled }

extension OrderStatusX on OrderStatus {
  /// التبويب الذي يظهر فيه الطلب. "سُلِّم" يبقى نشطاً حتى يؤكد العميل الاستلام.
  OrdersBucket get bucket {
    switch (this) {
      case OrderStatus.completed:
        return OrdersBucket.completed;
      case OrderStatus.cancelled:
        return OrdersBucket.cancelled;
      default:
        return OrdersBucket.active;
    }
  }

  /// ينتظر إجراءً من العميل (تأكيد الاستلام)
  bool get needsCustomerAction => this == OrderStatus.delivered;
}

/// ملخص طلب لقائمة "طلباتي"
class OrderSummary {
  final String id;
  final String reference; // مثل LV-20481
  final String laundryId;
  final String laundryName;
  final String? laundryLogoUrl;
  final DateTime createdAt;
  final OrderStatus status;
  final double total;
  final int itemCount;
  final List<OrderKind> kinds;

  /// من الـ backend: هل يسمح الإلغاء الآن؟ (يُستخدم في تفاصيل الطلب)
  final bool canCancel;

  const OrderSummary({
    required this.id,
    required this.reference,
    required this.laundryId,
    required this.laundryName,
    this.laundryLogoUrl,
    required this.createdAt,
    required this.status,
    required this.total,
    required this.itemCount,
    this.kinds = const [],
    this.canCancel = false,
  });
}
