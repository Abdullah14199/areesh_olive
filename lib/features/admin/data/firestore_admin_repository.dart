import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../core/error/failures.dart';
import '../../orders/data/order_mapper.dart';
import '../../orders/domain/order_domain.dart';
import '../../products/data/datasources/product_local_data_source.dart';
import '../../products/data/models/product_model.dart';
import '../../products/domain/entities/product.dart';
import '../../recipes/data/recipe_local_data_source.dart';
import '../../recipes/data/recipe_repository_impl.dart';
import '../../recipes/domain/recipe_domain.dart';
import '../../store/domain/store_settings.dart';
import '../../vouchers/data/voucher_mapper.dart';
import '../../vouchers/domain/voucher.dart';
import '../domain/admin_domain.dart';

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository(this._db, this._settings);
  final FirebaseFirestore? _db;
  final StoreSettingsRepository _settings;

  static const _notConfigured = Failure('firebase-not-configured');

  Future<Result<T>> _run<T>(Future<T> Function(FirebaseFirestore db) body) {
    final db = _db;
    if (db == null) return Future.value(const Err(_notConfigured));
    return guard(() => body(db), map: (e) {
      if (e is FirebaseException) {
        return switch (e.code) {
          'permission-denied' => const Failure('permission-denied'),
          'unavailable' => Failure.network,
          _ => Failure('unknown', e.message),
        };
      }
      return Failure('unknown', e.toString());
    });
  }

  Stream<List<T>> _watch<T>(
    Query<Map<String, dynamic>> Function(FirebaseFirestore db) query,
    T Function(String id, Map<String, dynamic> data) map,
  ) {
    final db = _db;
    if (db == null) return Stream.value(const []);
    return query(db).snapshots().map((s) => s.docs.map((d) => map(d.id, d.data())).toList());
  }

  // ---------------- Orders ----------------
  @override
  Stream<List<Order>> watchAllOrders() => _watch(
        (db) => db.collection('orders').orderBy('createdAt', descending: true),
        OrderMapper.fromJson,
      );

  @override
  Future<Result<void>> updateOrderStatus(String orderId, OrderStatus status) => _run((db) =>
      db.collection('orders').doc(orderId).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
        'statusHistory': FieldValue.arrayUnion([
          {'status': status.name, 'at': Timestamp.now()},
        ]),
      }));

  // ---------------- Products ----------------
  @override
  Stream<List<Product>> watchProducts() => _watch(
        (db) => db.collection('products'),
        ProductModel.fromJson,
      ).map((l) => l..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)));

  @override
  Future<Result<String>> saveProduct(Product p) => _run((db) async {
        final col = db.collection('products');
        final ref = p.id.isEmpty ? col.doc(_slug(p.name.en, col)) : col.doc(p.id);
        await ref.set({...ProductModel.toJson(p), 'updatedAt': FieldValue.serverTimestamp()});
        return ref.id;
      });

  @override
  Future<Result<void>> deleteProduct(String id) =>
      _run((db) => db.collection('products').doc(id).delete());

  // ---------------- Recipes ----------------
  @override
  Stream<List<Recipe>> watchRecipes() => _watch(
        (db) => db.collection('recipes'),
        RecipeRepositoryImpl.fromJson,
      ).map((l) => l..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)));

  @override
  Future<Result<String>> saveRecipe(Recipe r) => _run((db) async {
        final col = db.collection('recipes');
        final ref = r.id.isEmpty ? col.doc(_slug(r.title.en, col)) : col.doc(r.id);
        await ref.set({...RecipeRepositoryImpl.toJson(r), 'updatedAt': FieldValue.serverTimestamp()});
        return ref.id;
      });

  @override
  Future<Result<void>> deleteRecipe(String id) =>
      _run((db) => db.collection('recipes').doc(id).delete());

  @override
  Future<Result<void>> publishStarterCatalogue() => _run((db) async {
        final batch = db.batch();
        for (final p in ProductLocalDataSource.products) {
          batch.set(db.collection('products').doc(p.id), ProductModel.toJson(p), SetOptions(merge: true));
        }
        for (final r in RecipeLocalDataSource.recipes) {
          batch.set(db.collection('recipes').doc(r.id), RecipeRepositoryImpl.toJson(r), SetOptions(merge: true));
        }
        await batch.commit();
      });

  // ---------------- Vouchers ----------------
  @override
  Stream<List<Voucher>> watchVouchers() => _watch(
        (db) => db.collection('vouchers'),
        VoucherMapper.fromJson,
      ).map((l) => l
        ..sort((a, b) => (b.createdAt ?? DateTime(2000)).compareTo(a.createdAt ?? DateTime(2000))));

  @override
  Future<Result<void>> saveVoucher(Voucher v, {required bool isNew}) => _run((db) async {
        final code = Voucher.normalize(v.code);
        if (code.isEmpty) throw const Failure('voucher-code-required');
        final ref = db.collection('vouchers').doc(code);
        if (isNew) {
          await db.runTransaction((tx) async {
            if ((await tx.get(ref)).exists) throw const Failure('voucher-exists');
            tx.set(ref, {
              ...VoucherMapper.toJson(v),
              'usedCount': 0,
              'createdAt': FieldValue.serverTimestamp(),
            });
          });
        } else {
          await ref.update({...VoucherMapper.toJson(v), 'updatedAt': FieldValue.serverTimestamp()});
        }
      });

  @override
  Future<Result<void>> deleteVoucher(String code) =>
      _run((db) => db.collection('vouchers').doc(code).delete());

  @override
  Stream<List<VoucherRedemption>> watchRedemptions(String code) => _watch(
        (db) => db.collection('vouchers').doc(code).collection('redemptions'),
        (_, d) => VoucherMapper.redemptionFromJson(d),
      ).map((l) => l..sort((a, b) => (b.at ?? DateTime(2000)).compareTo(a.at ?? DateTime(2000))));

  // ---------------- Customers ----------------
  @override
  Stream<List<CustomerProfile>> watchCustomers() => _watch(
        (db) => db.collection('users'),
        (id, d) {
          final shipping = (d['shipping'] as Map?)?.cast<String, dynamic>() ?? const {};
          return CustomerProfile(
            uid: id,
            name: (d['name'] ?? shipping['fullName'] ?? '') as String,
            email: (d['email'] ?? '') as String,
            phone: (d['phone'] ?? shipping['phone'] ?? '') as String,
            city: (shipping['city'] ?? '') as String,
            createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
          );
        },
      );

  // ---------------- Settings ----------------
  @override
  Future<Result<void>> saveStoreSettings(StoreSettings settings) => _settings.save(settings);

  /// Readable id from the English name, e.g. "Early Harvest 500" → "early-harvest-500".
  static String _slug(String name, CollectionReference<Map<String, dynamic>> col) {
    final base = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final suffix = col.doc().id.substring(0, 4).toLowerCase();
    return base.isEmpty ? col.doc().id : '$base-$suffix';
  }
}
