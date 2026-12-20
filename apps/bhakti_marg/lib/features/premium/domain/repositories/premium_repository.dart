import '../../../../core/utils/typedefs.dart';
import '../entities/premium.dart';

abstract interface class PremiumRepository {
  /// Cached entitlement, available instantly at start-up.
  bool get isPremium;
  /// Purchase results from the store (purchases, restores, errors).
  Stream<PurchaseEvent> get events;
  ResultFuture<List<PremiumOffer>> getOffers();
  ResultFuture<void> buy(PremiumOffer offer);
  ResultFuture<void> restore();
}
