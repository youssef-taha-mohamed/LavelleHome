
import '../../../laundry/data/module/laundry_model.dart';

/// خطة اشتراك تقدمها مغسلة. كل شيء من الـ backend: لا نفترض تجديداً تلقائياً
/// ولا قواعد دفع. المغاسل التي لا تقدم اشتراكات لا تظهر لها خطط.
class SubscriptionPlan {
  final String id;
  final String name;
  final String? description;
  final String laundryId;
  final String laundryName;
  final double price;

  /// مدة الاشتراك بالأيام
  final int durationDays;

  /// نص جاهز للعرض (مثل "30 قطعة")
  final String? highlight;

  /// مزايا الخطة كنقاط نصية
  final List<String> benefits;

  /// الخدمات المشمولة (فارغة = حسب ما تذكره المزايا)
  final List<LaundryServiceType> services;

  /// الشروط كما يرسلها الـ backend (قد تكون فارغة)
  final List<String> terms;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    this.description,
    required this.laundryId,
    required this.laundryName,
    required this.price,
    required this.durationDays,
    this.highlight,
    this.benefits = const [],
    this.services = const [],
    this.terms = const [],
  });
}
