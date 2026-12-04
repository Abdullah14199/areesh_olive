import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/failures.dart';
import '../domain/voucher.dart';
import 'voucher_mapper.dart';

class FirestoreVoucherRepository implements VoucherRepository {
  FirestoreVoucherRepository(this._db);
  final FirebaseFirestore? _db;

  @override
  Future<Result<Voucher>> redeemable({
    required String code,
    required String userId,
    required double subtotal,
  }) async {
    final db = _db;
    if (db == null) return const Err(Failure('firebase-not-configured'));
    final normalized = Voucher.normalize(code);
    if (normalized.isEmpty) return const Err(Failure('voucher-not-found'));
    return guard(() async {
      final ref = db.collection('vouchers').doc(normalized);
      final snap = await ref.get();
      final data = snap.data();
      if (data == null) throw const Failure('voucher-not-found');
      final voucher = VoucherMapper.fromJson(snap.id, data);
      final problem = voucher.validate(subtotal: subtotal);
      if (problem != null) throw problem;
      if (voucher.oncePerCustomer) {
        final used = await ref.collection('redemptions').doc(userId).get();
        if (used.exists) throw const Failure('voucher-used');
      }
      return voucher;
    }, map: (e) {
      // Reading a code that doesn't exist (or isn't readable) → "not found".
      if (e is FirebaseException && e.code == 'permission-denied') return const Failure('voucher-not-found');
      if (e is FirebaseException && e.code == 'unavailable') return Failure.network;
      return Failure('unknown', e.toString());
    });
  }
}
