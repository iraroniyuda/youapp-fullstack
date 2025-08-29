
import '../../core/network/dio_client.dart';
import '../models/profile.dart';

class ProfileRepository {
  final _dio = DioClient.instance;

  Future<Profile> getProfile() async {
    final r = await _dio.get('/api/profile');
    return Profile.fromJson(r.data['data']);
  }

  Future<Profile> updateProfile(Profile p) async {
    final r = await _dio.put('/api/profile', data: p.toJson());
    return Profile.fromJson(r.data['data']);
  }
}
