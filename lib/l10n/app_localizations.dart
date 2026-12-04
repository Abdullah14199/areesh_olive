import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Areesh Olive'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Liquid gold from the groves of Al-Arish'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navShop;

  /// No description provided for @navRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get navRecipes;

  /// No description provided for @navBenefits.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get navBenefits;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'Our Story'**
  String get navAbout;

  /// No description provided for @navCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get navCart;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Cold-pressed olive oil from the heart of Sinai'**
  String get heroTitle;

  /// No description provided for @heroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Harvested by hand in Al-Arish, pressed within hours, delivered to your door.'**
  String get heroSubtitle;

  /// No description provided for @shopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get shopNow;

  /// No description provided for @discoverBenefits.
  ///
  /// In en, this message translates to:
  /// **'Why olive oil?'**
  String get discoverBenefits;

  /// No description provided for @featuredProducts.
  ///
  /// In en, this message translates to:
  /// **'Our oils'**
  String get featuredProducts;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @latestRecipes.
  ///
  /// In en, this message translates to:
  /// **'Cook with Areesh'**
  String get latestRecipes;

  /// No description provided for @storyTeaser.
  ///
  /// In en, this message translates to:
  /// **'Three generations of olive growers'**
  String get storyTeaser;

  /// No description provided for @readOurStory.
  ///
  /// In en, this message translates to:
  /// **'Read our story'**
  String get readOurStory;

  /// No description provided for @codBadge.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get codBadge;

  /// No description provided for @codBadgeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay when your oil arrives'**
  String get codBadgeSubtitle;

  /// No description provided for @badgeColdPressed.
  ///
  /// In en, this message translates to:
  /// **'Cold pressed'**
  String get badgeColdPressed;

  /// No description provided for @badgeColdPressedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Below 27°C, first press'**
  String get badgeColdPressedSubtitle;

  /// No description provided for @badgeFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh harvest'**
  String get badgeFresh;

  /// No description provided for @badgeFreshSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This season\'s olives'**
  String get badgeFreshSubtitle;

  /// No description provided for @badgeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Fast delivery'**
  String get badgeDelivery;

  /// No description provided for @badgeDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Across Egypt'**
  String get badgeDeliverySubtitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search oils…'**
  String get searchHint;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to your cart'**
  String get addedToCart;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights;

  /// No description provided for @tastingNotes.
  ///
  /// In en, this message translates to:
  /// **'Tasting notes'**
  String get tastingNotes;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'{amount} EGP'**
  String price(String amount);

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'{ml} ml'**
  String volume(int ml);

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No oils match your search'**
  String get noProducts;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get cartTitle;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// No description provided for @cartEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill it with a bottle of liquid gold.'**
  String get cartEmptySubtitle;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryFee;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @freeDeliveryHint.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} EGP more for free delivery'**
  String freeDeliveryHint(String amount);

  /// No description provided for @freeDeliveryUnlocked.
  ///
  /// In en, this message translates to:
  /// **'You unlocked free delivery!'**
  String get freeDeliveryUnlocked;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @deliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery details'**
  String get deliveryDetails;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phone;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City / Governorate'**
  String get city;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Street address, building, floor'**
  String get address;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes for the courier (optional)'**
  String get notes;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get cashOnDelivery;

  /// No description provided for @codDescription.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash when you receive your order. Online payment is coming soon.'**
  String get codDescription;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummary;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get placeOrder;

  /// No description provided for @orderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed!'**
  String get orderPlaced;

  /// No description provided for @orderPlacedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Order #{id} is on its way to the press room. We\'ll call you to confirm.'**
  String orderPlacedSubtitle(String id);

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue shopping'**
  String get continueShopping;

  /// No description provided for @viewOrders.
  ///
  /// In en, this message translates to:
  /// **'View my orders'**
  String get viewOrders;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Egyptian mobile number'**
  String get invalidPhone;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @joinUs.
  ///
  /// In en, this message translates to:
  /// **'Join the Areesh family'**
  String get joinUs;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a password reset link to your email.'**
  String get resetEmailSent;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signInToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Sign in to place your order and track it.'**
  String get signInToCheckout;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(String name);

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get myOrders;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t ordered yet'**
  String get noOrders;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order #{id}'**
  String orderNumber(String id);

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending confirmation'**
  String get statusPending;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusShipped.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get statusShipped;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @recipesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get recipesTitle;

  /// No description provided for @recipesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simple dishes that let great olive oil shine.'**
  String get recipesSubtitle;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get steps;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @servings.
  ///
  /// In en, this message translates to:
  /// **'{count} servings'**
  String servings(int count);

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @madeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with'**
  String get madeWith;

  /// No description provided for @areeshTip.
  ///
  /// In en, this message translates to:
  /// **'Areesh tip'**
  String get areeshTip;

  /// No description provided for @shopThisOil.
  ///
  /// In en, this message translates to:
  /// **'Get this oil'**
  String get shopThisOil;

  /// No description provided for @benefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'The value of olive oil'**
  String get benefitsTitle;

  /// No description provided for @benefitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A tradition the Mediterranean has trusted for thousands of years — and science agrees.'**
  String get benefitsSubtitle;

  /// No description provided for @healthNote.
  ///
  /// In en, this message translates to:
  /// **'This information is educational and does not replace advice from your doctor.'**
  String get healthNote;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'Who we are'**
  String get aboutTitle;

  /// No description provided for @ourValues.
  ///
  /// In en, this message translates to:
  /// **'What we believe in'**
  String get ourValues;

  /// No description provided for @ourJourney.
  ///
  /// In en, this message translates to:
  /// **'From tree to table'**
  String get ourJourney;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get errorNetwork;

  /// No description provided for @errorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get errorWrongCredentials;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account.'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get errorWeakPassword;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a moment.'**
  String get errorTooManyRequests;

  /// No description provided for @errorFirebaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Accounts and ordering will open soon. You can still browse the store.'**
  String get errorFirebaseNotConfigured;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @footerRights.
  ///
  /// In en, this message translates to:
  /// **'© {year} Areesh Olive. Made with love in Al-Arish, Sinai.'**
  String footerRights(int year);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @voucherLabel.
  ///
  /// In en, this message translates to:
  /// **'Voucher code'**
  String get voucherLabel;

  /// No description provided for @voucherApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get voucherApply;

  /// No description provided for @voucherRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get voucherRemove;

  /// No description provided for @voucherApplied.
  ///
  /// In en, this message translates to:
  /// **'{code} applied'**
  String voucherApplied(String code);

  /// No description provided for @voucherNotFound.
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t exist. Check the spelling.'**
  String get voucherNotFound;

  /// No description provided for @voucherExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired.'**
  String get voucherExpired;

  /// No description provided for @voucherExhausted.
  ///
  /// In en, this message translates to:
  /// **'This code has reached its usage limit.'**
  String get voucherExhausted;

  /// No description provided for @voucherUsed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already used this code.'**
  String get voucherUsed;

  /// No description provided for @voucherMinOrder.
  ///
  /// In en, this message translates to:
  /// **'Add more to your cart: this code needs a subtotal of {amount} EGP.'**
  String voucherMinOrder(String amount);

  /// No description provided for @ordersPaused.
  ///
  /// In en, this message translates to:
  /// **'We\'re not taking new orders right now. Please check back soon.'**
  String get ordersPaused;

  /// No description provided for @errorPermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errorPermission;

  /// No description provided for @ownerDashboard.
  ///
  /// In en, this message translates to:
  /// **'Owner dashboard'**
  String get ownerDashboard;

  /// No description provided for @ownerDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sales, orders, products and vouchers'**
  String get ownerDashboardSubtitle;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUs;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
