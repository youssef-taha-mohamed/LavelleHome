import '../../../laundry/domain/repository/laundry_repository.dart';
class CancellationNotAllowedException implements Exception {
  final String? message;

  const CancellationNotAllowedException([this.message]);
}

abstract class OrderActionsRepository {
  /// قواعد الإلغاء كلها عند الـ backend. التطبيق يعرض الزر فقط حين canCancel = true.
  Future<void> cancelOrder(String orderId);

  /// تأكيد العميل لاستلام الطلب. بعده يصبح الطلب "مكتمل" (القرار عند الـ backend).
  Future<void> confirmDelivery(String orderId);
}

enum CancelScenario { success, rejected, error, noConnection }

enum ConfirmScenario { success, error, noConnection }

class MockOrderActionsRepository implements OrderActionsRepository {
  final CancelScenario scenario;
  final ConfirmScenario confirmScenario;

  const MockOrderActionsRepository({
    this.scenario = CancelScenario.success,
    this.confirmScenario = ConfirmScenario.success,
  });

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

  @override
  Future<void> confirmDelivery(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 900));

    switch (confirmScenario) {
      case ConfirmScenario.error:
        throw Exception('mock server error');
      case ConfirmScenario.noConnection:
        throw const NoConnectionException();
      case ConfirmScenario.success:
        return;
    }
  }
}