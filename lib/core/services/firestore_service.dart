
import 'package:cloud_firestore/cloud_firestore.dart';

/// Central access point for Cloud Firestore.
///
/// Other features can use this service to access the database
/// without creating separate FirebaseFirestore instances.
class FirestoreService {
  // FirebaseFirestore instance shared across the application.
  final FirebaseFirestore database;

  FirestoreService({
    FirebaseFirestore? database,
  }) : database = database ?? FirebaseFirestore.instance;
}
