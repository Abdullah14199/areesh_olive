import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../core/localization/localized_text.dart';

/// Store-wide settings the owner edits from the dashboard. They change the
/// website and the mobile app live (Firestore `config/store`).
class StoreSettings extends Equatable {
  const StoreSettings({
    this.deliveryFee = 60,
    this.freeDeliveryThreshold = 1000,
    this.acceptingOrders = true,
    this.announcementEnabled = false,
    this.announcement = const LocalizedText('', ''),
    this.heroTitle = const LocalizedText('', ''),
    this.heroSubtitle = const LocalizedText('', ''),
    this.contactPhone = '',
    this.whatsapp = '',
    this.instagram = '',
    this.facebook = '',
  });

  /// Delivery fee in EGP. 0 means delivery is always free.
  final double deliveryFee;

  /// Orders with a subtotal at or above this get free delivery. 0 disables it.
  final double freeDeliveryThreshold;

  /// When false, customers can browse but checkout is paused.
  final bool acceptingOrders;

  /// Bar shown at the top of every page (e.g. "Free delivery this week!").
  final bool announcementEnabled;
  final LocalizedText announcement;

  /// Home page headline. Empty → the built-in text is used.
  final LocalizedText heroTitle;
  final LocalizedText heroSubtitle;

  final String contactPhone;
  final String whatsapp;
  final String instagram;
  final String facebook;

  bool get showAnnouncement =>
      announcementEnabled && (announcement.en.trim().isNotEmpty || announcement.ar.trim().isNotEmpty);

  StoreSettings copyWith({
    double? deliveryFee,
    double? freeDeliveryThreshold,
    bool? acceptingOrders,
    bool? announcementEnabled,
    LocalizedText? announcement,
    LocalizedText? heroTitle,
    LocalizedText? heroSubtitle,
    String? contactPhone,
    String? whatsapp,
    String? instagram,
    String? facebook,
  }) =>
      StoreSettings(
        deliveryFee: deliveryFee ?? this.deliveryFee,
        freeDeliveryThreshold: freeDeliveryThreshold ?? this.freeDeliveryThreshold,
        acceptingOrders: acceptingOrders ?? this.acceptingOrders,
        announcementEnabled: announcementEnabled ?? this.announcementEnabled,
        announcement: announcement ?? this.announcement,
        heroTitle: heroTitle ?? this.heroTitle,
        heroSubtitle: heroSubtitle ?? this.heroSubtitle,
        contactPhone: contactPhone ?? this.contactPhone,
        whatsapp: whatsapp ?? this.whatsapp,
        instagram: instagram ?? this.instagram,
        facebook: facebook ?? this.facebook,
      );

  factory StoreSettings.fromJson(Map<String, dynamic> j) => StoreSettings(
        deliveryFee: (j['deliveryFee'] as num? ?? 60).toDouble(),
        freeDeliveryThreshold: (j['freeDeliveryThreshold'] as num? ?? 1000).toDouble(),
        acceptingOrders: j['acceptingOrders'] as bool? ?? true,
        announcementEnabled: j['announcementEnabled'] as bool? ?? false,
        announcement: LocalizedText.fromJson(j['announcement']),
        heroTitle: LocalizedText.fromJson(j['heroTitle']),
        heroSubtitle: LocalizedText.fromJson(j['heroSubtitle']),
        contactPhone: (j['contactPhone'] ?? '') as String,
        whatsapp: (j['whatsapp'] ?? '') as String,
        instagram: (j['instagram'] ?? '') as String,
        facebook: (j['facebook'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'deliveryFee': deliveryFee,
        'freeDeliveryThreshold': freeDeliveryThreshold,
        'acceptingOrders': acceptingOrders,
        'announcementEnabled': announcementEnabled,
        'announcement': announcement.toJson(),
        'heroTitle': heroTitle.toJson(),
        'heroSubtitle': heroSubtitle.toJson(),
        'contactPhone': contactPhone,
        'whatsapp': whatsapp,
        'instagram': instagram,
        'facebook': facebook,
      };

  @override
  List<Object?> get props => [
        deliveryFee,
        freeDeliveryThreshold,
        acceptingOrders,
        announcementEnabled,
        announcement,
        heroTitle,
        heroSubtitle,
        contactPhone,
        whatsapp,
        instagram,
        facebook,
      ];
}

abstract interface class StoreSettingsRepository {
  /// Live settings; emits defaults when nothing is saved or offline.
  Stream<StoreSettings> watch();
  Future<Result<void>> save(StoreSettings settings);
}
