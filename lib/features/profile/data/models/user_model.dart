
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user.dart';

/// Represents a user's profile stored in Firestore.
class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? username;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.username,
    required this.createdAt,
  });

  /// Converts the user model into a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'username': username,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Creates a user model from a Firestore document.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      email: map['email'] as String,
      displayName: map['displayName'] as String?,
      photoUrl: map['photoUrl'] as String?,
      username: map['username'] as String?,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Converts the Firestore model into a domain entity.
  User toEntity() {
    return User(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      username: username,
      createdAt: createdAt,
    );
  }
}
