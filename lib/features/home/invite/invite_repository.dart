import 'package:yap/features/home/invite/models/invite_screen.dart';
import 'package:yap/features/home/invite/models/to_invite.dart';
import 'package:yap/utils/base_repository.dart';

class InviteRepository with BaseRepository {
  InviteRepository._internal();

  static InviteRepository get instance => _instance;

  static final _instance = InviteRepository._internal();

  @override
  Future<InviteScreenData> getInviteScreenData(String fromPageId) async {
    final response = await dio.get('/suggestions/invite_screen_data',
        queryParameters: {'from_page_id': fromPageId});
    try {
      final data = InviteScreenData.fromJson(response.data);

      return data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ToInviteData> getToInvite(int? paginationKey) async {
    try {
      final response = await dio
          .post('/suggestions/invite', data: {'pagination_key': paginationKey});
      final data = ToInviteData.fromJson(response.data);

      return data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<InviteScreenData> invite() async {
    final response = await dio.get('/suggestions/invite');
    try {
      final data = InviteScreenData.fromJson(response.data);

      return data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> inviteUser(int id) async {
    await dio.post('/suggestions/invite_num', data: {'id': id});
  }
}
