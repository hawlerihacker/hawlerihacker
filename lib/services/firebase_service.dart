import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:buckler_inspector/firebase_options.dart';
import 'package:buckler_inspector/models/inspection.dart';

class FirebaseService {
  FirebaseService._();

  static final FirebaseService instance = FirebaseService._();

  FirebaseFirestore? _firestore;

  Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _firestore = FirebaseFirestore.instance;
    } catch (_) {
      _firestore = null;
    }
  }

  Future<void> saveInspection(Inspection inspection) async {
    if (_firestore == null) {
      throw Exception('FirebaseService has not been initialized.');
    }

    await _firestore!.collection('inspections').doc(inspection.id).set(inspection.toJson());
  }
}
