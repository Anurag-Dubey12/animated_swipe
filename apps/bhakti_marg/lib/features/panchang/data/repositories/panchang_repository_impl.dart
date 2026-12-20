import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/panchang.dart';
import '../../domain/repositories/panchang_repository.dart';
import '../datasources/astro_calculator.dart';

class PanchangRepositoryImpl implements PanchangRepository {
  PanchangRepositoryImpl(this._calculator);
  final AstroCalculator _calculator;

  @override
  ResultFuture<Panchang> getPanchang(DateTime date, PanchangLocation location) =>
      guard(() async => _calculator.compute(date, location));

  @override
  ResultFuture<List<VratDay>> getVratDays(DateTime from, DateTime to, PanchangLocation location) =>
      guard(() async => _calculator.vratDays(from, to, location));
}
