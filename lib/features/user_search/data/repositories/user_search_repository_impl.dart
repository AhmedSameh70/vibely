import '../../domain/entities/public_user.dart';
import '../../domain/repositories/user_search_repository.dart';
import '../datasources/user_search_remote_data_source.dart';

class UserSearchRepositoryImpl implements UserSearchRepository {
  final UserSearchRemoteDataSource remoteDataSource;

  UserSearchRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<PublicUser?> searchUserByUsername(String username) async {
    // Resolve the username into its Firebase UID.
    final uid = await remoteDataSource.getUserIdByUsername(username);

    if (uid == null) {
      return null;
    }

    // Fetch the public profile and convert it into a domain entity.
    final publicUserModel = await remoteDataSource.getPublicUserById(uid);

    return publicUserModel?.toEntity();
  }
}
