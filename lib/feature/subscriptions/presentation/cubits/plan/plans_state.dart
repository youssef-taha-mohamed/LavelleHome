part of 'plans_cubit.dart';

class PlansState {
  final LavelleViewStatus status; // loading | success | error | noConnection
  final List<SubscriptionPlan> plans;

  const PlansState({
    this.status = LavelleViewStatus.loading,
    this.plans = const [],
  });
}


