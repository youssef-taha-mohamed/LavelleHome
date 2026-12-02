import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../data/repository/offers_repository.dart';
import '../../domain/entities/offer.dart';

part 'offers_state.dart';

class OffersCubit extends Cubit<OffersState> {
  final OffersRepository _repository;

  OffersCubit(this._repository) : super(const OffersState());

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(state.copyWith(status: LavelleViewStatus.loading));

    try {
      final offers = await _repository.fetchOffers();
      emit(state.copyWith(status: LavelleViewStatus.success, offers: offers));
    } on NoConnectionException {
      emit(state.copyWith(status: LavelleViewStatus.noConnection));
    } catch (_) {
      emit(state.copyWith(status: LavelleViewStatus.error));
    }
  }

  void selectFilter(OffersFilter filter) =>
      emit(state.copyWith(filter: filter));
}
