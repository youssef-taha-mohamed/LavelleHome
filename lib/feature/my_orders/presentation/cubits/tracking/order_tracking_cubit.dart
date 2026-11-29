import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../laundry/domain/repository/laundry_repository.dart';
import '../../../data/module/order_summary.dart';
import '../../../data/module/order_tracking.dart';
import '../../../domain/repository/order_tracking_repository.dart';

part 'order_tracking_state.dart';

class OrderTrackingCubit extends Cubit<OrderTrackingState> {
  final OrderTrackingRepository _repository;
  final String orderId;

  OrderTrackingCubit(this._repository, this.orderId, {OrderSummary? preview})
    : super(OrderTrackingState(preview: preview));

  /// [silent] = true أثناء التحديث الدوري: نُبقي المعروض ولا نعرض هيكل تحميل،
  /// وأي خطأ مؤقت يُتجاهل (تبقى آخر بيانات ناجحة).
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      emit(OrderTrackingState(preview: state.preview));
    }

    try {
      final tracking = await _repository.fetchTracking(orderId);
      emit(
        OrderTrackingState(
          status: LavelleViewStatus.success,
          tracking: tracking,
          preview: state.preview,
        ),
      );
    } on NoConnectionException {
      if (silent && state.tracking != null) return;
      emit(
        OrderTrackingState(
          status: LavelleViewStatus.noConnection,
          preview: state.preview,
        ),
      );
    } catch (_) {
      if (silent && state.tracking != null) return;
      emit(
        OrderTrackingState(
          status: LavelleViewStatus.error,
          preview: state.preview,
        ),
      );
    }
  }
}
