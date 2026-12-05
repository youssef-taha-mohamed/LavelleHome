import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../laundry/domain/repository/laundry_repository.dart';
import '../../../data/repository/plans_repository.dart';
import '../../../domain/entities/subscription_plan.dart';

part 'plans_state.dart';

class PlansCubit extends Cubit<PlansState> {
  final PlansRepository _repository;
  final String? laundryId;

  PlansCubit(this._repository, {this.laundryId}) : super(const PlansState());

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const PlansState());

    try {
      final plans = await _repository.fetchPlans(laundryId: laundryId);
      emit(PlansState(status: LavelleViewStatus.success, plans: plans));
    } on NoConnectionException {
      emit(
        PlansState(status: LavelleViewStatus.noConnection, plans: state.plans),
      );
    } catch (_) {
      emit(PlansState(status: LavelleViewStatus.error, plans: state.plans));
    }
  }
}
