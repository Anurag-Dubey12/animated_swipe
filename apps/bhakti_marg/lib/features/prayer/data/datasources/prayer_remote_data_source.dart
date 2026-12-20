import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/remote_content_client.dart';
import '../models/prayer_model.dart';

abstract interface class PrayerRemoteDataSource {
  Future<List<PrayerModel>> fetchPrayers();
}

class PrayerRemoteDataSourceImpl implements PrayerRemoteDataSource {
  PrayerRemoteDataSourceImpl(this._client);
  final RemoteContentClient _client;

  @override
  Future<List<PrayerModel>> fetchPrayers() async {
    final docs = await _client.fetchCollection(Collections.prayers);
    return docs.map(PrayerModel.fromJson).toList()..sort((a, b) => a.order.compareTo(b.order));
  }
}
