import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../domain/entities/premium.dart';

/// Google Play Billing / StoreKit via `in_app_purchase`, with the entitlement
/// cached locally so the app starts ad-free instantly for members.
///
/// For production, also verify purchase tokens on a server (e.g. a Firebase
/// Function calling the Play Developer API) before trusting them fully.
class StoreBillingDataSource {
  StoreBillingDataSource(this._store, [InAppPurchase? iap]) : _iapOverride = iap;
  final KeyValueStore _store;
  final InAppPurchase? _iapOverride;
  InAppPurchase get _iap => _iapOverride ?? InAppPurchase.instance;
  static const _key = 'premium.product';

  final _events = StreamController<PurchaseEvent>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _sub;

  String? get ownedProduct => _store.getString(_key);
  Stream<PurchaseEvent> get events => _events.stream;

  /// Starts listening to the store. Safe to call on platforms without billing.
  void start() {
    if (_sub != null) return;
    try {
      _sub = _iap.purchaseStream.listen(_onPurchases, onError: (Object e) => _events.add(PurchaseEvent(PurchaseOutcome.failed, message: '$e')));
    } catch (_) {
      // Billing not available (tests, desktop).
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.pending:
          _events.add(const PurchaseEvent(PurchaseOutcome.pending));
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          if (PremiumProducts.all.contains(p.productID)) {
            await _store.setString(_key, p.productID);
            _events.add(PurchaseEvent(p.status == PurchaseStatus.purchased ? PurchaseOutcome.purchased : PurchaseOutcome.restored));
          }
        case PurchaseStatus.canceled:
          _events.add(const PurchaseEvent(PurchaseOutcome.cancelled));
        case PurchaseStatus.error:
          _events.add(PurchaseEvent(PurchaseOutcome.failed, message: p.error?.message));
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }

  Future<List<PremiumOffer>> offers() async {
    if (!await _iap.isAvailable()) throw const ServerException('Store not available');
    final r = await _iap.queryProductDetails(PremiumProducts.all);
    return [
      for (final d in r.productDetails)
        PremiumOffer(
          productId: d.id,
          plan: d.id == PremiumProducts.lifetime ? PremiumPlan.lifetime : PremiumPlan.yearly,
          price: d.price,
          title: d.title,
        ),
    ]..sort((a, b) => a.plan.index.compareTo(b.plan.index));
  }

  Future<void> buy(String productId) async {
    final r = await _iap.queryProductDetails({productId});
    if (r.productDetails.isEmpty) throw const ServerException('Product not found');
    await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: r.productDetails.first));
  }

  Future<void> restore() => _iap.restorePurchases();
}
