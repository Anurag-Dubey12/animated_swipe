import 'package:equatable/equatable.dart';

enum PremiumPlan { lifetime, yearly }

/// A purchasable plan as priced by the store (price is localised there).
class PremiumOffer extends Equatable {
  const PremiumOffer({required this.productId, required this.plan, required this.price, required this.title});
  final String productId;
  final PremiumPlan plan;
  final String price;
  final String title;
  @override
  List<Object?> get props => [productId, price];
}

enum PurchaseOutcome { purchased, restored, pending, cancelled, failed }

class PurchaseEvent extends Equatable {
  const PurchaseEvent(this.outcome, {this.message});
  final PurchaseOutcome outcome;
  final String? message;
  @override
  List<Object?> get props => [outcome, message];
}
