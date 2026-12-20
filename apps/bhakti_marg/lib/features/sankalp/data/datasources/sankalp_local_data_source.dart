import '../../../../core/storage/key_value_store.dart';
import '../../domain/entities/sankalp.dart';
import '../models/sankalp_model.dart';

abstract interface class SankalpLocalDataSource {
  List<Sankalp> read();
  Future<void> write(List<Sankalp> items);
}

class SankalpLocalDataSourceImpl implements SankalpLocalDataSource {
  SankalpLocalDataSourceImpl(this._store);
  final KeyValueStore _store;
  static const _key = 'sankalp.v1';

  @override
  List<Sankalp> read() => (_store.getJsonList(_key) ?? const []).map(SankalpModel.fromJson).toList();

  @override
  Future<void> write(List<Sankalp> items) => _store.setJsonList(_key, items.map(SankalpModel.toJson).toList());
}
