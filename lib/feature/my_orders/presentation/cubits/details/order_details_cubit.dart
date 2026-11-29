import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../laundry/domain/repository/laundry_repository.dart';
import '../../../data/module/my_order_details.dart';
import '../../../data/module/order_summary.dart';
import '../../../domain/repository/order_details_repository.dart';

part 'order_details_state.dart';

class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  final OrderDetailsRepository _repository;
  final String orderId;

  OrderDetailsCubit(this._repository, this.orderId, {OrderSummary? preview})
    : super(OrderDetailsState(preview: preview));

  Future<void> load() async {
    emit(OrderDetailsState(preview: state.preview));
    try {
      final details = await _repository.fetchDetails(orderId);
      emit(
        OrderDetailsState(
          status: LavelleViewStatus.success,
          details: details,
          preview: state.preview,
        ),
      );
    } on NoConnectionException {
      emit(
        OrderDetailsState(
          status: LavelleViewStatus.noConnection,
          preview: state.preview,
        ),
      );
    } catch (_) {
      emit(
        OrderDetailsState(
          status: LavelleViewStatus.error,
          preview: state.preview,
        ),
      );
    }
  }
}
