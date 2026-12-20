import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/premium.dart';
import '../repositories/premium_repository.dart';

class GetPremiumOffers implements UseCase<List<PremiumOffer>, NoParams> {
  const GetPremiumOffers(this._repo);
  final PremiumRepository _repo;
  @override
  ResultFuture<List<PremiumOffer>> call(NoParams params) => _repo.getOffers();
}

class BuyPremium implements UseCase<void, PremiumOffer> {
  const BuyPremium(this._repo);
  final PremiumRepository _repo;
  @override
  ResultFuture<void> call(PremiumOffer offer) => _repo.buy(offer);
}

class RestorePremium implements UseCase<void, NoParams> {
  const RestorePremium(this._repo);
  final PremiumRepository _repo;
  @override
  ResultFuture<void> call(NoParams params) => _repo.restore();
}
