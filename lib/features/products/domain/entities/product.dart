import 'package:equatable/equatable.dart';

import '../../../../core/localization/localized_text.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.description,
    required this.tastingNotes,
    required this.highlights,
    required this.category,
    required this.categoryId,
    required this.price,
    required this.volumeMl,
    required this.accentColor,
    this.compareAtPrice,
    this.imageUrl,
    this.inStock = true,
    this.featured = false,
    this.sortOrder = 0,
  });

  final String id;
  final LocalizedText name;
  final LocalizedText shortDescription;
  final LocalizedText description;
  final LocalizedText tastingNotes;
  final List<LocalizedText> highlights;
  final LocalizedText category;
  final String categoryId;
  final double price;
  final double? compareAtPrice;
  final int volumeMl;

  /// ARGB colour of the oil in the bottle illustration (used when no image).
  final int accentColor;
  final String? imageUrl;
  final bool inStock;
  final bool featured;
  final int sortOrder;

  bool get onSale => compareAtPrice != null && compareAtPrice! > price;

  @override
  List<Object?> get props => [id, price, inStock, volumeMl, name];
}
