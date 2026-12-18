
import '../../../user_search/domain/entities/public_user.dart';

class PublicUserModel {
  final String uid;
  final String username;
  final String? displayName;
  final String? photoUrl;

  const PublicUserModel({
    required this.uid,
    required this.username,
    this.displayName,
    this.photoUrl,
  });

  // Convert Firestore data into a PublicUserModel.
  factory PublicUserModel.fromMap(Map<String, dynamic> map) {
    return PublicUserModel(
      uid: map['uid'] as String,
      username: map['username'] as String,
      displayName: map['displayName'] as String?,
      photoUrl: map['photoUrl'] as String?,
    );
  }

  // Convert the data model into a domain entity.
  PublicUser toEntity() {
    return PublicUser(
      uid: uid,
      username: username,
      displayName: displayName,
      photoUrl: photoUrl,
    );
  }
}
