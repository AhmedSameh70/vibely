
/// Represents a user's profile in the application.
class User {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? username;
  final DateTime createdAt;

  const User({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.username,
    required this.createdAt,
  });
}
