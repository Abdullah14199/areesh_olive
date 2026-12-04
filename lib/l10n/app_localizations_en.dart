// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Areesh Olive';

  @override
  String get tagline => 'Liquid gold from the groves of Al-Arish';

  @override
  String get navHome => 'Home';

  @override
  String get navShop => 'Shop';

  @override
  String get navRecipes => 'Recipes';

  @override
  String get navBenefits => 'Benefits';

  @override
  String get navAbout => 'Our Story';

  @override
  String get navCart => 'Cart';

  @override
  String get navAccount => 'Account';

  @override
  String get heroTitle => 'Cold-pressed olive oil from the heart of Sinai';

  @override
  String get heroSubtitle => 'Harvested by hand in Al-Arish, pressed within hours, delivered to your door.';

  @override
  String get shopNow => 'Shop now';

  @override
  String get discoverBenefits => 'Why olive oil?';

  @override
  String get featuredProducts => 'Our oils';

  @override
  String get viewAll => 'View all';

  @override
  String get latestRecipes => 'Cook with Areesh';

  @override
  String get storyTeaser => 'Three generations of olive growers';

  @override
  String get readOurStory => 'Read our story';

  @override
  String get codBadge => 'Cash on delivery';

  @override
  String get codBadgeSubtitle => 'Pay when your oil arrives';

  @override
  String get badgeColdPressed => 'Cold pressed';

  @override
  String get badgeColdPressedSubtitle => 'Below 27°C, first press';

  @override
  String get badgeFresh => 'Fresh harvest';

  @override
  String get badgeFreshSubtitle => 'This season\'s olives';

  @override
  String get badgeDelivery => 'Fast delivery';

  @override
  String get badgeDeliverySubtitle => 'Across Egypt';

  @override
  String get searchHint => 'Search oils…';

  @override
  String get all => 'All';

  @override
  String get addToCart => 'Add to cart';

  @override
  String get addedToCart => 'Added to your cart';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get inStock => 'In stock';

  @override
  String get quantity => 'Quantity';

  @override
  String get description => 'Description';

  @override
  String get highlights => 'Highlights';

  @override
  String get tastingNotes => 'Tasting notes';

  @override
  String price(String amount) {
    return '$amount EGP';
  }

  @override
  String volume(int ml) {
    return '$ml ml';
  }

  @override
  String get noProducts => 'No oils match your search';

  @override
  String get cartTitle => 'Your cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartEmptySubtitle => 'Fill it with a bottle of liquid gold.';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get deliveryFee => 'Delivery';

  @override
  String get free => 'Free';

  @override
  String get total => 'Total';

  @override
  String get checkout => 'Checkout';

  @override
  String get remove => 'Remove';

  @override
  String freeDeliveryHint(String amount) {
    return 'Add $amount EGP more for free delivery';
  }

  @override
  String get freeDeliveryUnlocked => 'You unlocked free delivery!';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get deliveryDetails => 'Delivery details';

  @override
  String get fullName => 'Full name';

  @override
  String get phone => 'Mobile number';

  @override
  String get city => 'City / Governorate';

  @override
  String get address => 'Street address, building, floor';

  @override
  String get notes => 'Notes for the courier (optional)';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get cashOnDelivery => 'Cash on delivery';

  @override
  String get codDescription => 'Pay in cash when you receive your order. Online payment is coming soon.';

  @override
  String get orderSummary => 'Order summary';

  @override
  String get placeOrder => 'Place order';

  @override
  String get orderPlaced => 'Order placed!';

  @override
  String orderPlacedSubtitle(String id) {
    return 'Order #$id is on its way to the press room. We\'ll call you to confirm.';
  }

  @override
  String get continueShopping => 'Continue shopping';

  @override
  String get viewOrders => 'View my orders';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidPhone => 'Enter a valid Egyptian mobile number';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get joinUs => 'Join the Areesh family';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetEmailSent => 'We sent a password reset link to your email.';

  @override
  String get noAccount => 'New here? Create an account';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signInToCheckout => 'Sign in to place your order and track it.';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'At least 6 characters';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get guest => 'Guest';

  @override
  String get myOrders => 'My orders';

  @override
  String get noOrders => 'You haven\'t ordered yet';

  @override
  String orderNumber(String id) {
    return 'Order #$id';
  }

  @override
  String get statusPending => 'Pending confirmation';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusShipped => 'Out for delivery';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get recipesTitle => 'Recipes';

  @override
  String get recipesSubtitle => 'Simple dishes that let great olive oil shine.';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get steps => 'Method';

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String servings(int count) {
    return '$count servings';
  }

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get madeWith => 'Made with';

  @override
  String get areeshTip => 'Areesh tip';

  @override
  String get shopThisOil => 'Get this oil';

  @override
  String get benefitsTitle => 'The value of olive oil';

  @override
  String get benefitsSubtitle => 'A tradition the Mediterranean has trusted for thousands of years — and science agrees.';

  @override
  String get healthNote => 'This information is educational and does not replace advice from your doctor.';

  @override
  String get aboutTitle => 'Who we are';

  @override
  String get ourValues => 'What we believe in';

  @override
  String get ourJourney => 'From tree to table';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork => 'No connection. Check your internet and try again.';

  @override
  String get errorWrongCredentials => 'Email or password is incorrect.';

  @override
  String get errorEmailInUse => 'This email already has an account.';

  @override
  String get errorWeakPassword => 'Choose a stronger password.';

  @override
  String get errorTooManyRequests => 'Too many attempts. Try again in a moment.';

  @override
  String get errorFirebaseNotConfigured => 'Accounts and ordering will open soon. You can still browse the store.';

  @override
  String get retry => 'Retry';

  @override
  String get close => 'Close';

  @override
  String footerRights(int year) {
    return '© $year Areesh Olive. Made with love in Al-Arish, Sinai.';
  }

  @override
  String get back => 'Back';

  @override
  String get discount => 'Discount';

  @override
  String get voucherLabel => 'Voucher code';

  @override
  String get voucherApply => 'Apply';

  @override
  String get voucherRemove => 'Remove';

  @override
  String voucherApplied(String code) {
    return '$code applied';
  }

  @override
  String get voucherNotFound => 'This code doesn\'t exist. Check the spelling.';

  @override
  String get voucherExpired => 'This code has expired.';

  @override
  String get voucherExhausted => 'This code has reached its usage limit.';

  @override
  String get voucherUsed => 'You\'ve already used this code.';

  @override
  String voucherMinOrder(String amount) {
    return 'Add more to your cart: this code needs a subtotal of $amount EGP.';
  }

  @override
  String get ordersPaused => 'We\'re not taking new orders right now. Please check back soon.';

  @override
  String get errorPermission => 'You don\'t have permission to do that.';

  @override
  String get ownerDashboard => 'Owner dashboard';

  @override
  String get ownerDashboardSubtitle => 'Sales, orders, products and vouchers';

  @override
  String get contactUs => 'Contact us';
}
