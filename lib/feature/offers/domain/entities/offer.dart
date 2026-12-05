import '../../../laundry/data/laundry_details.dart';
import '../../../laundry/data/module/laundry_model.dart';

/// مصدر العرض: المنصة (لافيل) أو مغسلة بعينها
enum OfferSource { platform, laundry }

/// عرض في تبويب "العروض". كل النصوص تأتي من الـ backend، ولا نخترع كوبونات
/// أو قواعد خصم: [highlight] نص جاهز للعرض (مثل "20%" أو "مجاناً").
class Offer {
  final String id;
  final String title;
  final String? description;
  final OfferSource source;
  final OfferKind kind;
  final String? highlight;

  /// المغسلة صاحبة العرض (أو المشاركة فيه). null = عرض عام للمنصة.
  final String? laundryId;
  final String? laundryName;

  /// الخدمات المشمولة (قد تكون فارغة = كل الخدمات)
  final List<LaundryServiceType> services;

  /// null = بدون تاريخ انتهاء
  final DateTime? validUntil;

  /// معرّف خطة الاشتراك لو العرض من نوع اشتراك (لفتح تفاصيلها مباشرة)
  final String? planId;

  /// شروط العرض كما يرسلها الـ backend (لا نخترع شروطاً). قد تكون فارغة.
  final List<String> terms;

  const Offer({
    required this.id,
    required this.title,
    this.description,
    this.source = OfferSource.laundry,
    this.kind = OfferKind.discount,
    this.highlight,
    this.laundryId,
    this.laundryName,
    this.services = const [],
    this.validUntil,
    this.planId,
    this.terms = const [],
  });

  /// الأيام المتبقية (null لو بلا تاريخ)
  int? get daysLeft {
    if (validUntil == null) return null;
    final today = DateTime.now();
    final end = DateTime(validUntil!.year, validUntil!.month, validUntil!.day);
    return end.difference(DateTime(today.year, today.month, today.day)).inDays;
  }

  /// ينتهي خلال 3 أيام أو أقل
  bool get endingSoon => (daysLeft ?? 99) <= 3;
}
