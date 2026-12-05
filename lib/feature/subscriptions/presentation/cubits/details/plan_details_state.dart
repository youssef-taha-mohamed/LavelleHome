part of 'plan_details_cubit.dart';

class PlanDetailsState {
  final LavelleViewStatus status;

  /// من القائمة (إن وُجدت) ليظهر المحتوى فوراً، وتتحدث بعد التحميل
  final SubscriptionPlan? plan;

  const PlanDetailsState({this.status = LavelleViewStatus.loading, this.plan});
}
