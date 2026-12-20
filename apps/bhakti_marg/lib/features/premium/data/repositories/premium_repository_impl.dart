import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/premium.dart';
import '../../domain/repositories/premium_repository.dart';
import '../datasources/store_billing_data_source.dart';

class PremiumRepositoryImpl implements PremiumRepository {
  PremiumRepositoryImpl(this._billing);
  final StoreBillingDataSource _billing;

  @override
  bool get isPremium => _billing.ownedProduct != null;

  @override
  Stream<PurchaseEvent> get events => _billing.events;

  @override
  ResultFuture<List<PremiumOffer>> getOffers() => guard(_billing.offers);

  @override
  ResultFuture<void> buy(PremiumOffer offer) => guard(() => _billing.buy(offer.productId));

  @override
  ResultFuture<void> restore() => guard(_billing.restore);
}
