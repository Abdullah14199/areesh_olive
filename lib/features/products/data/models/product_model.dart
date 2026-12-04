import '../../../../core/localization/localized_text.dart';
import '../../domain/entities/product.dart';

/// Maps the Firestore `products/{id}` document to/from the domain entity.
abstract final class ProductModel {
  static Product fromJson(String id, Map<String, dynamic> json) => Product(
        id: id,
        name: LocalizedText.fromJson(json['name']),
        shortDescription: LocalizedText.fromJson(json['shortDescription']),
        description: LocalizedText.fromJson(json['description']),
        tastingNotes: LocalizedText.fromJson(json['tastingNotes']),
        highlights: localizedList(json['highlights']),
        category: LocalizedText.fromJson(json['category']),
        categoryId: (json['categoryId'] ?? 'oil') as String,
        price: (json['price'] as num? ?? 0).toDouble(),
        compareAtPrice: (json['compareAtPrice'] as num?)?.toDouble(),
        volumeMl: (json['volumeMl'] as num? ?? 0).toInt(),
        accentColor: (json['accentColor'] as num? ?? 0xFFC9A227).toInt(),
        imageUrl: json['imageUrl'] as String?,
        inStock: json['inStock'] as bool? ?? true,
        featured: json['featured'] as bool? ?? false,
        sortOrder: (json['sortOrder'] as num? ?? 0).toInt(),
      );

  static Map<String, dynamic> toJson(Product p) => {
        'name': p.name.toJson(),
        'shortDescription': p.shortDescription.toJson(),
        'description': p.description.toJson(),
        'tastingNotes': p.tastingNotes.toJson(),
        'highlights': p.highlights.map((h) => h.toJson()).toList(),
        'category': p.category.toJson(),
        'categoryId': p.categoryId,
        'price': p.price,
        if (p.compareAtPrice != null) 'compareAtPrice': p.compareAtPrice,
        'volumeMl': p.volumeMl,
        'accentColor': p.accentColor,
        if (p.imageUrl != null) 'imageUrl': p.imageUrl,
        'inStock': p.inStock,
        'featured': p.featured,
        'sortOrder': p.sortOrder,
      };
}
