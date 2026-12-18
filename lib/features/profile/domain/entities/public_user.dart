
class PublicUser {
  final String uid;
  final String username;
  final String? displayName;
  final String? photoUrl;

  const PublicUser({
    required this.uid,
    required this.username,
    this.displayName,
    this.photoUrl,
  });
}
