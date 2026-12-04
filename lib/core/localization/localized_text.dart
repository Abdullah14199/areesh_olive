import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// A piece of content stored in both English and Arabic.
/// Firestore shape: `{ "en": "...", "ar": "..." }`.
class LocalizedText extends Equatable {
  const LocalizedText(this.en, this.ar);

  final String en;
  final String ar;

  factory LocalizedText.fromJson(Object? json) {
    if (json is Map) {
      return LocalizedText(
        (json['en'] ?? '').toString(),
        (json['ar'] ?? json['en'] ?? '').toString(),
      );
    }
    final s = json?.toString() ?? '';
    return LocalizedText(s, s);
  }

  Map<String, String> toJson() => {'en': en, 'ar': ar};

  String of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

  String forCode(String code) => code == 'ar' ? ar : en;

  @override
  List<Object?> get props => [en, ar];
}

List<LocalizedText> localizedList(Object? json) =>
    (json as List? ?? const []).map(LocalizedText.fromJson).toList();
