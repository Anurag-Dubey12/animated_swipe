import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/ads/ads_service.dart';
import '../../../../core/services/entitlements.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/premium.dart';
import '../../domain/repositories/premium_repository.dart';
import '../../domain/usecases/premium_usecases.dart';

class PremiumState extends Equatable {
  const PremiumState({this.isPremium = false, this.offers = const [], this.loadingOffers = false, this.busy = false, this.storeError, this.lastEvent});
  final bool isPremium;
  final List<PremiumOffer> offers;
  final bool loadingOffers;
  final bool busy;
  final String? storeError;
  final PurchaseEvent? lastEvent;

  PremiumState copyWith({bool? isPremium, List<PremiumOffer>? offers, bool? loadingOffers, bool? busy, String? storeError, PurchaseEvent? lastEvent}) => PremiumState(
        isPremium: isPremium ?? this.isPremium,
        offers: offers ?? this.offers,
        loadingOffers: loadingOffers ?? this.loadingOffers,
        busy: busy ?? this.busy,
        storeError: storeError,
        lastEvent: lastEvent,
      );

  @override
  List<Object?> get props => [isPremium, offers, loadingOffers, busy, storeError, lastEvent];
}

/// Global: owns the Bhakti Plus entitlement and pushes it to ads and gates.
class PremiumCubit extends Cubit<PremiumState> {
  PremiumCubit({
    required PremiumRepository repository,
    required GetPremiumOffers getOffers,
    required BuyPremium buy,
    required RestorePremium restore,
    required Entitlements entitlements,
    required AdsService ads,
  })  : _repo = repository,
        _getOffers = getOffers,
        _buy = buy,
        _restore = restore,
        _entitlements = entitlements,
        _ads = ads,
        super(PremiumState(isPremium: repository.isPremium)) {
    _apply(repository.isPremium);
    _sub = repository.events.listen(_onEvent);
  }

  final PremiumRepository _repo;
  final GetPremiumOffers _getOffers;
  final BuyPremium _buy;
  final RestorePremium _restore;
  final Entitlements _entitlements;
  final AdsService _ads;
  late final StreamSubscription<PurchaseEvent> _sub;

  void _apply(bool premium) {
    _entitlements.premium.value = premium;
    _ads.premium = premium;
  }

  void _onEvent(PurchaseEvent e) {
    final premium = _repo.isPremium;
    _apply(premium);
    emit(state.copyWith(isPremium: premium, busy: e.outcome == PurchaseOutcome.pending, lastEvent: e));
  }

  Future<void> loadOffers() async {
    emit(state.copyWith(loadingOffers: true));
    final r = await _getOffers(const NoParams());
    r.match(
      (f) => emit(state.copyWith(loadingOffers: false, storeError: f.message)),
      (o) => emit(state.copyWith(loadingOffers: false, offers: o)),
    );
  }

  Future<void> buy(PremiumOffer offer) async {
    emit(state.copyWith(busy: true));
    final r = await _buy(offer);
    r.match((f) => emit(state.copyWith(busy: false, storeError: f.message)), (_) {});
  }

  Future<void> restore() async {
    emit(state.copyWith(busy: true));
    final r = await _restore(const NoParams());
    emit(state.copyWith(busy: false, storeError: r.fold((f) => f.message, (_) => null)));
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
