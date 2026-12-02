import '../../../laundry/data/laundry_details.dart';
import '../../../laundry/data/module/laundry_model.dart';
import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../domain/entities/offer.dart';

abstract class OffersRepository {
  /// العروض السارية فقط (المنتهية يستبعدها الـ backend)
  Future<List<Offer>> fetchOffers();
}

enum OffersScenario { normal, empty, error, noConnection }

class MockOffersRepository implements OffersRepository {
  final OffersScenario scenario;

  const MockOffersRepository({this.scenario = OffersScenario.normal});

  @override
  Future<List<Offer>> fetchOffers() async {
    await Future.delayed(const Duration(milliseconds: 800));

    switch (scenario) {
      case OffersScenario.error:
        throw Exception('mock server error');
      case OffersScenario.noConnection:
        throw const NoConnectionException();
      case OffersScenario.empty:
        return const [];
      case OffersScenario.normal:
        break;
    }

    final now = DateTime.now();
    return [
      // عرض عام من المنصة
      Offer(
        id: 'of1',
        title: 'خصم 20% على أول طلب',
        description: 'للعملاء الجدد على كل الخدمات',
        source: OfferSource.platform,
        highlight: '20%',
        validUntil: now.add(const Duration(days: 20)),
        terms: const ['للعملاء الجدد فقط', 'يسري على الطلب الأول'],
      ),
      // عرض منصة بمشاركة مغسلة، ينتهي قريباً
      Offer(
        id: 'of2',
        title: 'كي مجاني مع كل غسيل',
        description: 'عرض لفترة محدودة',
        source: OfferSource.platform,
        highlight: 'مجاناً',
        laundryId: 'l1',
        laundryName: 'لافيل مدينتي',
        services: [LaundryServiceType.ironing],
        validUntil: now.add(const Duration(days: 2)),
      ),
      // اشتراك من مغسلة
      Offer(
        id: 'of3',
        title: 'باقة العائلة الشهرية',
        description: '30 قطعة غسيل وكي بسعر مخفّض',
        source: OfferSource.laundry,
        kind: OfferKind.subscription,
        highlight: '30 قطعة',
        laundryId: 'l1',
        laundryName: 'لافيل مدينتي',
        services: [LaundryServiceType.washing, LaundryServiceType.ironing],
        terms: const ['مدة الاشتراك 30 يوماً', 'يشمل الغسيل والكي فقط'],
      ),
      Offer(
        id: 'of4',
        title: 'تنظيف السجاد بخصم 15%',
        source: OfferSource.laundry,
        highlight: '15%',
        laundryId: 'l3',
        laundryName: 'الأميرة للسجاد',
        services: [LaundryServiceType.carpet],
        validUntil: now.add(const Duration(days: 10)),
      ),
      // بدون تاريخ انتهاء
      Offer(
        id: 'of5',
        title: 'خصم على الغسيل بالقطعة',
        description: 'يسري على كل القطع',
        source: OfferSource.laundry,
        highlight: '10%',
        laundryId: 'l2',
        laundryName: 'مغسلة النور',
        services: [LaundryServiceType.washing],
      ),
      Offer(
        id: 'of6',
        title: 'تنظيف جاف بسعر خاص',
        source: OfferSource.laundry,
        kind: OfferKind.package,
        highlight: 'سعر خاص',
        laundryId: 'l4',
        laundryName: 'بريق الشروق',
        services: [LaundryServiceType.dryCleaning],
        validUntil: now.add(const Duration(days: 30)),
      ),
    ];
  }
}
