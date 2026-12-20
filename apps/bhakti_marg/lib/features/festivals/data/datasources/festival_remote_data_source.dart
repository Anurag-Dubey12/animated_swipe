import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/remote_content_client.dart';
import '../models/festival_model.dart';

abstract interface class FestivalRemoteDataSource {
  Future<List<FestivalModel>> fetchFestivals();
}

class FestivalRemoteDataSourceImpl implements FestivalRemoteDataSource {
  FestivalRemoteDataSourceImpl(this._client);
  final RemoteContentClient _client;

  @override
  Future<List<FestivalModel>> fetchFestivals() async =>
      (await _client.fetchCollection(Collections.festivals)).map(FestivalModel.fromJson).toList();
}
