import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/remote_content_client.dart';
import '../models/deity_model.dart';

abstract interface class DeityRemoteDataSource {
  Future<List<DeityModel>> fetchDeities();
}

class DeityRemoteDataSourceImpl implements DeityRemoteDataSource {
  DeityRemoteDataSourceImpl(this._client);
  final RemoteContentClient _client;

  @override
  Future<List<DeityModel>> fetchDeities() async {
    final docs = await _client.fetchCollection(Collections.deities);
    return docs.map(DeityModel.fromJson).toList()..sort((a, b) => a.order.compareTo(b.order));
  }
}
