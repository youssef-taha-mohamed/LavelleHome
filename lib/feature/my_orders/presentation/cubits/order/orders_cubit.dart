import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../laundry/domain/repository/laundry_repository.dart';
import '../../../data/module/order_summary.dart';
import '../../../domain/repository/orders_repository.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepository _repository;

  OrdersCubit(this._repository) : super(const OrdersState());

  /// [silent] = true أثناء السحب للتحديث أو عند العودة للتبويب (بدون هيكل تحميل)
  Future<void> load({bool silent = false}) async {
    if (!silent) emit(state.copyWith(status: LavelleViewStatus.loading));

    try {
      final orders = await _repository.fetchOrders();
      emit(state.copyWith(status: LavelleViewStatus.success, orders: orders));
    } on NoConnectionException {
      emit(state.copyWith(status: LavelleViewStatus.noConnection));
    } catch (_) {
      emit(state.copyWith(status: LavelleViewStatus.error));
    }
  }

  void selectBucket(OrdersBucket bucket) =>
      emit(state.copyWith(bucket: bucket));
}
