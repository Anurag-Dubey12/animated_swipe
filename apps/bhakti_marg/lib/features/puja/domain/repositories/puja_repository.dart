import '../../../../core/utils/typedefs.dart';
import '../entities/puja_record.dart';

abstract interface class PujaRepository {
  ResultVoid saveRecord(PujaRecord record);
  ResultFuture<List<PujaRecord>> getRecords();
}
