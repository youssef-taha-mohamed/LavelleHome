import '../../../laundry/data/module/laundry_model.dart';
import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../domain/entities/subscription_plan.dart';

abstract class PlansRepository {
  /// [laundryId] لتصفية خطط مغسلة بعينها (من تفاصيل المغسلة)
  Future<List<SubscriptionPlan>> fetchPlans({String? laundryId});

  Future<SubscriptionPlan> fetchPlan(String id);
}

enum PlansScenario { normal, empty, error, noConnection }

class MockPlansRepository implements PlansRepository {
  final PlansScenario scenario;

  const MockPlansRepository({this.scenario = PlansScenario.normal});

  static const _plans = [
    SubscriptionPlan(
      id: 'p1',
      name: 'باقة العائلة الشهرية',
      description: 'غسيل وكي لكل أفراد العائلة بسعر مخفّض.',
      laundryId: 'l1',
      laundryName: 'لافيل مدينتي',
      price: 350,
      durationDays: 30,
      highlight: '30 قطعة',
      benefits: [
        '30 قطعة غسيل وكي خلال مدة الاشتراك',
        'تعليق أو تطبيق لكل قطعة',
        'استلام وتوصيل حسب خدمة المغسلة',
      ],
      services: [LaundryServiceType.washing, LaundryServiceType.ironing],
      terms: ['مدة الاشتراك 30 يوماً', 'يشمل الغسيل والكي فقط'],
    ),
    SubscriptionPlan(
      id: 'p2',
      name: 'باقة الأفراد',
      laundryId: 'l1',
      laundryName: 'لافيل مدينتي',
      price: 150,
      durationDays: 30,
      highlight: '12 قطعة',
      benefits: ['12 قطعة غسيل وكي خلال مدة الاشتراك'],
      services: [LaundryServiceType.washing, LaundryServiceType.ironing],
    ),
    SubscriptionPlan(
      id: 'p3',
      name: 'باقة التوفير',
      description: 'مناسبة للاستخدام الأسبوعي.',
      laundryId: 'l2',
      laundryName: 'مغسلة النور',
      price: 200,
      durationDays: 30,
      benefits: ['كي أسبوعي لعدد محدد من القطع', 'سعر ثابت طوال الاشتراك'],
      services: [LaundryServiceType.ironing],
    ),
    SubscriptionPlan(
      id: 'p4',
      name: 'باقة التنظيف الجاف',
      laundryId: 'l4',
      laundryName: 'بريق الشروق',
      price: 480,
      durationDays: 60,
      highlight: '6 قطع',
      benefits: ['6 قطع تنظيف جاف خلال مدة الاشتراك'],
      services: [LaundryServiceType.dryCleaning],
      terms: ['مدة الاشتراك 60 يوماً'],
    ),
  ];

  Future<void> _gate() async {
    await Future.delayed(const Duration(milliseconds: 700));
    switch (scenario) {
      case PlansScenario.error:
        throw Exception('mock server error');
      case PlansScenario.noConnection:
        throw const NoConnectionException();
      case PlansScenario.empty:
      case PlansScenario.normal:
        break;
    }
  }

  @override
  Future<List<SubscriptionPlan>> fetchPlans({String? laundryId}) async {
    await _gate();
    if (scenario == PlansScenario.empty) return const [];
    return laundryId == null
        ? _plans
        : _plans.where((p) => p.laundryId == laundryId).toList();
  }

  @override
  Future<SubscriptionPlan> fetchPlan(String id) async {
    await _gate();
    return _plans.firstWhere(
      (p) => p.id == id,
      orElse: () => throw Exception('not found'),
    );
  }
}
