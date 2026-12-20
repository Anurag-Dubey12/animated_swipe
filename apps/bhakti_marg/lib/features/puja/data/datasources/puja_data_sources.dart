import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/user_scope.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../domain/entities/puja_record.dart';
import '../models/puja_record_model.dart';

abstract interface class PujaLocalDataSource {
  List<PujaRecord> read();
  Future<void> write(List<PujaRecord> records);
}

class PujaLocalDataSourceImpl implements PujaLocalDataSource {
  PujaLocalDataSourceImpl(this._store);
  final KeyValueStore _store;
  static const _key = 'puja.records.v1';

  @override
  List<PujaRecord> read() => (_store.getJsonList(_key) ?? const []).map(PujaRecordModel.fromJson).toList();

  @override
  Future<void> write(List<PujaRecord> records) => _store.setJsonList(_key, records.map(PujaRecordModel.toJson).toList());
}

abstract interface class PujaRemoteDataSource {
  Future<void> upsert(PujaRecord record);
}

class PujaRemoteDataSourceImpl implements PujaRemoteDataSource {
  PujaRemoteDataSourceImpl(this._scope);
  final UserScope _scope;

  @override
  Future<void> upsert(PujaRecord record) async =>
      _scope.collection(Collections.pujaRecords)?.doc(record.id).set(PujaRecordModel.toJson(record));
}
