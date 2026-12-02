part of 'offers_cubit.dart';

enum OffersFilter { all, platform, laundry }

class OffersState {
  final LavelleViewStatus status; // loading | success | error | noConnection
  final List<Offer> offers;
  final OffersFilter filter;

  const OffersState({
    this.status = LavelleViewStatus.loading,
    this.offers = const [],
    this.filter = OffersFilter.all,
  });

  List<Offer> get visible {
    switch (filter) {
      case OffersFilter.all:
        return offers;
      case OffersFilter.platform:
        return offers.where((o) => o.source == OfferSource.platform).toList();
      case OffersFilter.laundry:
        return offers.where((o) => o.source == OfferSource.laundry).toList();
    }
  }

  OffersState copyWith({
    LavelleViewStatus? status,
    List<Offer>? offers,
    OffersFilter? filter,
  }) {
    return OffersState(
      status: status ?? this.status,
      offers: offers ?? this.offers,
      filter: filter ?? this.filter,
    );
  }
}
