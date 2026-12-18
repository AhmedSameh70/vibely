
import '../../domain/entities/user.dart';
import '../../../user_search/domain/entities/public_user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_data_source.dart';

// Implements user profile operations using Firestore.
class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<User?> getUserById(String uid) async {
    final userModel = await remoteDataSource.getUserById(uid);

    return userModel?.toEntity();
  }

  @override
  Future<PublicUser?> getPublicUserById(String uid) async {
    final publicUserModel =
    await remoteDataSource.getPublicUserById(uid);

    return publicUserModel?.toEntity();
  }
}
