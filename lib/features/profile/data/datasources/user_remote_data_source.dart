
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/public_user_model.dart';
import '../models/user_model.dart';

/// Handles direct communication with Firestore.
class UserRemoteDataSource {
  final FirebaseFirestore database;

  UserRemoteDataSource({
    required this.database,
  });

  // Reference to the users collection.
  CollectionReference<Map<String, dynamic>> get _usersCollection {
    return database.collection('users');
  }

  // Reference to the usernames collection.
  CollectionReference<Map<String, dynamic>> get _usernamesCollection {
    return database.collection('usernames');
  }

  /// Saves a user's profile using their Firebase UID.
  Future<void> saveUser(UserModel user) async {
    await _usersCollection.doc(user.uid).set(
      user.toMap(),
      SetOptions(merge: true),
    );
  }

  /// Atomically reserves a unique username and creates the user profile.

  Future<void> registerUserWithUsername(UserModel user) async {
    final username = user.username?.trim().toLowerCase();

    if (username == null || username.isEmpty) {
      throw Exception('Username cannot be empty.');
    }

    final usernameRef = _usernamesCollection.doc(username);
    final userRef = _usersCollection.doc(user.uid);

    // Public profile contains only information visible to other users.
    final publicProfileRef =
    database.collection('public_profiles').doc(user.uid);

    await database.runTransaction((transaction) async {
      final usernameSnapshot = await transaction.get(usernameRef);

      if (usernameSnapshot.exists) {
        throw Exception('Username is already taken.');
      }

      // Reserve the username.
      transaction.set(usernameRef, {
        'uid': user.uid,
        'username': username,
      });

      // Save the private user profile.
      transaction.set(
        userRef,
        user.toMap(),
        SetOptions(merge: true),
      );

      // Save the public user profile without email or private account data.
      transaction.set(publicProfileRef, {
        'uid': user.uid,
        'username': username,
        'displayName': user.displayName,
        'photoUrl': user.photoUrl,
      });
    });
  }


  /// Retrieves a user profile using their unique UID.
  Future<UserModel?> getUserById(String uid) async {
    final document = await _usersCollection.doc(uid).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return UserModel.fromMap(document.data()!);
  }

  /// Finds the UID associated with a username.
  Future<String?> getUserIdByUsername(String username) async {
    final normalizedUsername = username.trim().toLowerCase();

    final document =
    await _usernamesCollection.doc(normalizedUsername).get();

    if (!document.exists) {
      return null;
    }

    return document.data()?['uid'] as String?;
  }

  // Fetch a user's public profile using their UID.
  Future<PublicUserModel?> getPublicUserById(String uid) async {
    final document = await database
        .collection('public_profiles')
        .doc(uid)
        .get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return PublicUserModel.fromMap(document.data()!);
  }
}
