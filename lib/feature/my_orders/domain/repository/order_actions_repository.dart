import '../../../laundry/domain/repository/laundry_repository.dart';

/// يرفضه الـ backend لأن الإلغاء لم يعد مسموحاً (مثلاً وصل المندوب)
class CancellationNotAllowedException implements Exception {
  final String? message;

  const CancellationNotAllowedException([this.message]);
}

abstract class OrderActionsRepository {
  /// قواعد الإلغاء كلها عند الـ backend. التطبيق يعرض الزر فقط حين canCancel = true.
  Future<void> cancelOrder(String orderId);
}

enum CancelScenario { success, rejected, error, noConnection }

class MockOrderActionsRepository implements OrderActionsRepository {
  final CancelScenario scenario;

  const MockOrderActionsRepository({this.scenario = CancelScenario.success});

  @override
  Future<void> cancelOrder(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 900));

    switch (scenario) {
      case CancelScenario.rejected:
        throw const CancellationNotAllowedException();
      case CancelScenario.error:
        throw Exception('mock server error');
      case CancelScenario.noConnection:
        throw const NoConnectionException();
      case CancelScenario.success:
        return;
    }
  }
}
