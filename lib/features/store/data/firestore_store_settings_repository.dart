import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/error/failures.dart';
import '../domain/store_settings.dart';

class FirestoreStoreSettingsRepository implements StoreSettingsRepository {
  FirestoreStoreSettingsRepository(this._db);
  final FirebaseFirestore? _db;

  DocumentReference<Map<String, dynamic>>? get _doc => _db?.collection('config').doc('store');

  @override
  Stream<StoreSettings> watch() async* {
    final doc = _doc;
    if (doc == null) {
      yield const StoreSettings();
      return;
    }
    try {
      yield* doc.snapshots().map((s) => StoreSettings.fromJson(s.data() ?? const {}));
    } catch (e) {
      debugPrint('Store settings unavailable ($e) — using defaults');
      yield const StoreSettings();
    }
  }

  @override
  Future<Result<void>> save(StoreSettings settings) async {
    final doc = _doc;
    if (doc == null) return const Err(Failure('firebase-not-configured'));
    return guard(() => doc.set({...settings.toJson(), 'updatedAt': FieldValue.serverTimestamp()}));
  }
}
