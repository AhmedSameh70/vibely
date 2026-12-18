
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/public_user_model.dart';

class UserSearchRemoteDataSource {
  final FirebaseFirestore database;

  UserSearchRemoteDataSource({
    required this.database,
  });

  // Reference to the username index collection.
  CollectionReference<Map<String, dynamic>>
  get _usernamesCollection {
    return database.collection('usernames');
  }

  // Reference to the public profiles collection.
  CollectionReference<Map<String, dynamic>>
  get _publicProfilesCollection {
    return database.collection('public_profiles');
  }

  // Find a user's UID using their username.
  Future<String?> getUserIdByUsername(String username) async {
    final normalizedUsername = username.trim().toLowerCase();

    final document = await _usernamesCollection
        .doc(normalizedUsername)
        .get();

    if (!document.exists) {
      return null;
    }

    return document.data()?['uid'] as String?;
  }

  // Retrieve a user's public profile using their UID.
  Future<PublicUserModel?> getPublicUserById(String uid) async {
    final document = await _publicProfilesCollection
        .doc(uid)
        .get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return PublicUserModel.fromMap(document.data()!);
  }
}
