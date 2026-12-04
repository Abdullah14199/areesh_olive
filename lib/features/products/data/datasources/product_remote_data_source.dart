import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/product.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  ProductRemoteDataSource(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('products');

  Future<List<Product>> fetchAll() async {
    final snap = await _col.get();
    final list = snap.docs.map((d) => ProductModel.fromJson(d.id, d.data())).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  Stream<List<Product>> watchAll() => _col.snapshots().map((snap) =>
      snap.docs.map((d) => ProductModel.fromJson(d.id, d.data())).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)));

  Future<Product?> fetchOne(String id) async {
    final doc = await _col.doc(id).get();
    final data = doc.data();
    return data == null ? null : ProductModel.fromJson(doc.id, data);
  }
}
