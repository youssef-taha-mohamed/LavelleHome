
import '../../../laundry/domain/repository/laundry_repository.dart';

abstract class RatingRepository {
  /// [stars] من 1 إلى 5. التعليق اختياري. التقييم يخص الطلب (والمغسلة) من طرف الـ backend.
  Future<void> submitRating({
    required String orderId,
    required int stars,
    String? comment,
  });
}

enum RatingScenario { success, error, noConnection }

class MockRatingRepository implements RatingRepository {
  final RatingScenario scenario;

  const MockRatingRepository({this.scenario = RatingScenario.success});

  @override
  Future<void> submitRating({
    required String orderId,
    required int stars,
    String? comment,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    switch (scenario) {
      case RatingScenario.error:
        throw Exception('mock server error');
      case RatingScenario.noConnection:
        throw const NoConnectionException();
      case RatingScenario.success:
        return;
    }
  }
}
