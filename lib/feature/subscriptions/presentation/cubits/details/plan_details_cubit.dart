import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../laundry/domain/repository/laundry_repository.dart';
import '../../../data/repository/plans_repository.dart';
import '../../../domain/entities/subscription_plan.dart';

part 'plan_details_state.dart';

class PlanDetailsCubit extends Cubit<PlanDetailsState> {
  final PlansRepository _repository;
  final String planId;

  PlanDetailsCubit(this._repository, this.planId, {SubscriptionPlan? preview})
    : super(
        PlanDetailsState(
          status: preview == null
              ? LavelleViewStatus.loading
              : LavelleViewStatus.success,
          plan: preview,
        ),
      );

  Future<void> load() async {
    if (state.plan == null) emit(const PlanDetailsState());

    try {
      final plan = await _repository.fetchPlan(planId);
      emit(PlanDetailsState(status: LavelleViewStatus.success, plan: plan));
    } on NoConnectionException {
      // عندنا نسخة من القائمة: نكتفي بها بدل شاشة خطأ
      if (state.plan == null) {
        emit(const PlanDetailsState(status: LavelleViewStatus.noConnection));
      }
    } catch (_) {
      if (state.plan == null) {
        emit(const PlanDetailsState(status: LavelleViewStatus.error));
      }
    }
  }
}
