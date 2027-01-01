// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'Ceylon Review';

  @override
  String get tagline => 'தீவு முழுவதும் நீங்கள் விரும்பும் இடங்கள்';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navMap => 'வரைபடம்';

  @override
  String get navRanks => 'தரவரிசை';

  @override
  String get navPost => 'பதிவிடு';

  @override
  String get navFeed => 'ஃபீடு';

  @override
  String get navProfile => 'நீங்கள்';

  @override
  String get navSaved => 'சேமித்தவை';

  @override
  String get name => 'பெயர்';

  @override
  String get email => 'மின்னஞ்சல்';

  @override
  String get password => 'கடவுச்சொல்';

  @override
  String get enterYourName => 'உங்கள் பெயரை உள்ளிடவும்';

  @override
  String get enterValidEmail => 'சரியான மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get passwordMin6 =>
      'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்';

  @override
  String get explore => 'ஆராயுங்கள்';

  @override
  String get createAccount => 'கணக்கை உருவாக்கவும்';

  @override
  String get alreadyHaveAccountSignIn => 'ஏற்கனவே கணக்கு உள்ளதா? உள்நுழையவும்';

  @override
  String get newHereCreateAccount => 'புதியவரா? கணக்கை உருவாக்கவும்';

  @override
  String get forgotPassword => 'கடவுச்சொல் மறந்துவிட்டதா?';

  @override
  String get accountCreatedCheckEmail =>
      'கணக்கு உருவாக்கப்பட்டது! உறுதிப்படுத்த உங்கள் மின்னஞ்சலைப் பார்த்து, பின் உள்நுழையவும்.';

  @override
  String get genericConnectionError =>
      'ஏதோ தவறு நடந்தது. இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get resetYourPassword => 'கடவுச்சொல்லை மீட்டமைக்கவும்';

  @override
  String get sendResetLink => 'மீட்டமைப்பு இணைப்பை அனுப்பவும்';

  @override
  String get cancel => 'ரத்துசெய்';

  @override
  String get checkYourEmail => 'உங்கள் மின்னஞ்சலைப் பார்க்கவும்';

  @override
  String resetLinkSent(String email) {
    return '$email க்கு கணக்கு இருந்தால், மீட்டமைப்பு இணைப்பு அனுப்பப்பட்டுள்ளது.';
  }

  @override
  String get done => 'முடிந்தது';

  @override
  String get setNewPassword => 'புதிய கடவுச்சொல்லை அமைக்கவும்';

  @override
  String get newPassword => 'புதிய கடவுச்சொல்';

  @override
  String get confirmPassword => 'கடவுச்சொல்லை உறுதிப்படுத்தவும்';

  @override
  String get passwordsDontMatch => 'கடவுச்சொற்கள் பொருந்தவில்லை';

  @override
  String get updatePassword => 'கடவுச்சொல்லைப் புதுப்பிக்கவும்';

  @override
  String get couldNotUpdatePassword =>
      'கடவுச்சொல்லைப் புதுப்பிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get discoverSriLanka => 'இலங்கையைக் கண்டறியுங்கள்';

  @override
  String get ayubowan => 'வணக்கம்!';

  @override
  String ayubowanUser(String name) {
    return 'வணக்கம், $name!';
  }

  @override
  String get whereToNext => 'இலங்கையில் அடுத்து எங்கே?';

  @override
  String get searchHint => 'கடற்கரைகள், கொத்து, அருவிகள்…';

  @override
  String homeKicker(String weekday) {
    return '$weekday · இலங்கை';
  }

  @override
  String homeGreeting(String name) {
    return 'வணக்கம், $name — இன்று எங்கே?';
  }

  @override
  String get homeGreetingGuest => 'இன்று எங்கே?';

  @override
  String get trendingThisWeek => 'இந்த வாரம் பிரபலமானவை';

  @override
  String get couldNotLoadPlaces => 'இடங்களை ஏற்ற முடியவில்லை.';

  @override
  String get pullToRefreshError =>
      'ஏதோ தவறு நடந்தது. புதுப்பிக்க கீழே இழுக்கவும்.';

  @override
  String noPlacesFound(String query) {
    return '\"$query\" க்கு இடங்கள் கிடைக்கவில்லை';
  }

  @override
  String get community => 'சமூகம்';

  @override
  String get filters => 'வடிப்பான்கள்';

  @override
  String get sortBy => 'வரிசைப்படுத்து';

  @override
  String get price => 'விலை';

  @override
  String get priceLevel => 'விலை நிலை';

  @override
  String get openNow => 'இப்போது திறந்துள்ளது';

  @override
  String get closed => 'மூடப்பட்டுள்ளது';

  @override
  String opensTime(String time) {
    return '$time க்கு திறக்கும்';
  }

  @override
  String closesTime(String time) {
    return '$time க்கு மூடும்';
  }

  @override
  String get reset => 'மீட்டமை';

  @override
  String get apply => 'பயன்படுத்து';

  @override
  String get reviews => 'விமர்சனங்கள்';

  @override
  String get photos => 'புகைப்படங்கள்';

  @override
  String get travellerPhotos => 'பயணிகளின் புகைப்படங்கள்';

  @override
  String get whatPeopleSaid => 'மக்கள் சொன்னது';

  @override
  String get mostHelpful => 'மிகவும் பயனுள்ளது';

  @override
  String get share => 'பகிர்';

  @override
  String get hours => 'நேரங்கள்';

  @override
  String get getDirections => 'வழிகாட்டுதல்';

  @override
  String get directionsOpenInMapTab =>
      'வழிகாட்டுதல் வரைபடத் தாவலில் திறக்கும்.';

  @override
  String get writeAReview => 'விமர்சனம் எழுதுங்கள்';

  @override
  String get couldNotLoadThisPlace => 'இந்த இடத்தை ஏற்ற முடியவில்லை.';

  @override
  String get couldNotLoadReviews => 'விமர்சனங்களை ஏற்ற முடியவில்லை.';

  @override
  String get noReviewsYetBeFirst =>
      'இன்னும் விமர்சனங்கள் இல்லை — உங்கள் வருகையைப் பகிரும் முதல் நபராகுங்கள்!';

  @override
  String nReviews(String count) {
    return '$count விமர்சனங்கள்';
  }

  @override
  String youRated(String rating) {
    return 'நீங்கள்: $rating★';
  }

  @override
  String get viewPlace => 'இடத்தைப் பார்க்கவும்';

  @override
  String get place => 'இடம்';

  @override
  String get chooseAPlace => 'ஒரு இடத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get chooseAPlaceToReview =>
      'விமர்சிக்க ஒரு இடத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get yourRating => 'உங்கள் மதிப்பீடு';

  @override
  String get tapStarsToRate =>
      'உங்கள் வருகையை மதிப்பிட நட்சத்திரங்களைத் தட்டவும்.';

  @override
  String get yourReview => 'உங்கள் விமர்சனம்';

  @override
  String get shareWhatYouLoved =>
      'நீங்கள் விரும்பியதைப் பகிருங்கள் — உணவு, காட்சிகள், வரவேற்பு…';

  @override
  String get tellUsMore =>
      'இன்னும் கொஞ்சம் சொல்லுங்கள் — குறைந்தது 10 எழுத்துகள்.';

  @override
  String get addPhotosOptional =>
      'புகைப்படங்களைச் சேர்க்கவும் (விருப்பம், அதிகபட்சம் 3)';

  @override
  String get camera => 'கேமரா';

  @override
  String get gallery => 'கேலரி';

  @override
  String get postReview => 'விமர்சனத்தைப் பதிவிடு';

  @override
  String get reviewPostedThankYou => 'விமர்சனம் பதிவிடப்பட்டது. நன்றி!';

  @override
  String get thisPlaceNoLongerExists => 'இந்த இடம் இப்போது இல்லை.';

  @override
  String get addAPlace => 'இடத்தைச் சேர்க்கவும்';

  @override
  String get addPlace => 'இடம் சேர்';

  @override
  String get nameRequired => 'பெயர் தேவை';

  @override
  String get category => 'வகை';

  @override
  String get pickACategory => 'ஒரு வகையைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get district => 'மாவட்டம்';

  @override
  String get chooseADistrict => 'ஒரு மாவட்டத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get districtRequired => 'மாவட்டம் தேவை';

  @override
  String get descriptionOptional => 'விளக்கம் (விருப்பம்)';

  @override
  String get photoOptional => 'புகைப்படம் (விருப்பம்)';

  @override
  String get locationTapMap =>
      'இடம் — வரைபடத்தைத் தட்டவும் அல்லது உங்கள் இருப்பிடத்தைப் பயன்படுத்தவும்';

  @override
  String get searchTownOrLandmark => 'ஊர் அல்லது அடையாள இடத்தைத் தேடுங்கள்';

  @override
  String get searchExampleHint => 'எ.கா: எல்ல, காலி கோட்டை';

  @override
  String get useMyCurrentLocation => 'என் தற்போதைய இருப்பிடத்தைப் பயன்படுத்து';

  @override
  String get enableLocationToUse =>
      'உங்கள் இருப்பிடத்தைப் பயன்படுத்த இருப்பிடச் சேவையை இயக்கவும்.';

  @override
  String get dropAPin => 'இடத்திற்காக ஒரு பின்னை வைக்கவும்.';

  @override
  String get openingHoursOptional => 'திறக்கும் நேரங்கள் (விருப்பம்)';

  @override
  String get opensAt => 'திறக்கும் நேரம்';

  @override
  String get closesAt => 'மூடும் நேரம்';

  @override
  String get couldNotAddPlace =>
      'இடத்தைச் சேர்க்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get leaderboard => 'தரவரிசைப் பட்டியல்';

  @override
  String get couldNotLoadLeaderboard => 'தரவரிசைப் பட்டியலை ஏற்ற முடியவில்லை.';

  @override
  String nPts(String points) {
    return '$points புள்ளிகள்';
  }

  @override
  String ptsToReach(String points, String rank) {
    return '#$rank ஐ அடைய $points புள்ளிகள்';
  }

  @override
  String get language => 'மொழி';

  @override
  String get systemDefault => 'கணினி இயல்புநிலை';

  @override
  String get yourReviews => 'உங்கள் விமர்சனங்கள்';

  @override
  String get yourFavorites => 'உங்கள் பிடித்தவை';

  @override
  String get couldNotLoadYourReviews => 'உங்கள் விமர்சனங்களை ஏற்ற முடியவில்லை.';

  @override
  String get couldNotLoadYourFavorites =>
      'உங்கள் பிடித்தவற்றை ஏற்ற முடியவில்லை.';

  @override
  String get noReviewsYetVisit =>
      'இன்னும் விமர்சனங்கள் இல்லை. ஒரு இடத்திற்குச் சென்று உங்கள் அனுபவத்தைப் பகிருங்கள்!';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String get map => 'வரைபடம்';

  @override
  String get search => 'தேடல்';

  @override
  String get comingSoon => 'விரைவில் வருகிறது.';

  @override
  String get couldNotLoadMap => 'வரைபடத்தை ஏற்ற முடியவில்லை.';

  @override
  String get categoryAll => 'அனைத்தும்';

  @override
  String get categoryAllPlaces => 'அனைத்து இடங்களும்';

  @override
  String get categoryFood => 'உணவு';

  @override
  String get categoryNature => 'இயற்கை';

  @override
  String get categoryBeaches => 'கடற்கரைகள்';

  @override
  String get categoryHotels => 'ஹோட்டல்கள்';

  @override
  String get categoryTemples => 'கோவில்கள்';

  @override
  String get categoryShopping => 'கடைத்தொகுப்பு';

  @override
  String nPlaces(String count) {
    return '$count இடங்கள்';
  }

  @override
  String get categoryBlurbAll =>
      'தீவு முழுவதும் பயணிகள் மதிப்பிட்ட அனைத்து இடங்களும்.';

  @override
  String get categoryBlurbFood => 'சோறு கறி, கொத்து கடைகள் மற்றும் கடல் உணவு.';

  @override
  String get categoryBlurbNature =>
      'மழைக்காடுகள், நீர்வீழ்ச்சிகள் மற்றும் மலைப்பாதைகள்.';

  @override
  String get categoryBlurbBeaches =>
      'பொன்னிற கடற்கரைகள், அலைகள் மற்றும் அமைதியான குடாக்கள்.';

  @override
  String get categoryBlurbHotels =>
      'கடற்கரை குடில்கள் முதல் மலைநாட்டு பங்களாக்கள் வரை தங்குமிடங்கள்.';

  @override
  String get categoryBlurbTemples =>
      'பழமையான தூபிகள், குகைக் கோவில்கள் மற்றும் புனித தலங்கள்.';

  @override
  String get categoryBlurbShopping =>
      'சந்தைகள், கடைகள் மற்றும் கைவினைப் பொருட்கள்.';

  @override
  String get placesYoullLove => 'நீங்கள் விரும்பும் இடங்கள்';

  @override
  String get exploreSriLanka => 'இலங்கையை ஆராயுங்கள்';

  @override
  String get cantFindAddPlace =>
      'கண்டுபிடிக்க முடியவில்லையா? இந்த இடத்தைச் சேர்க்கவும்';

  @override
  String get locationAccessSortByDistance =>
      'தூரத்தின்படி வரிசைப்படுத்த இருப்பிட அணுகலை இயக்கவும்.';

  @override
  String noResultsFoundForQuery(String query) {
    return '\"$query\" க்கு முடிவுகள் இல்லை.';
  }

  @override
  String get searchFailedCheckConnection =>
      'தேடல் தோல்வியடைந்தது — உங்கள் இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get leaderboardEmptyState =>
      'முதலில் ஒரு விமர்சனத்தை பதிவிட்டு #1 ஐப் பெறுங்கள்!';

  @override
  String get you => 'நீங்கள்';

  @override
  String get noFavoritesYetTapHeart =>
      'இன்னும் பிடித்தவை இல்லை. நீங்கள் விரும்பும் இடத்தில் இதயத்தைத் தட்டவும்!';

  @override
  String get aPlace => 'ஒரு இடம்';

  @override
  String get reportReview => 'புகார் செய்';

  @override
  String get reportThisReview => 'இந்த விமர்சனத்தை புகார் செய்யுங்கள்';

  @override
  String get reportReasonSpam => 'ஸ்பேம்';

  @override
  String get reportReasonInappropriate => 'பொருத்தமற்றது';

  @override
  String get reportReasonFake => 'போலி அல்லது தவறான தகவல்';

  @override
  String get reportReasonOther => 'மற்றவை';

  @override
  String get reportNoteOptional => 'கூடுதல் விவரங்கள் (விருப்பம்)';

  @override
  String get submitReport => 'புகாரை சமர்ப்பிக்கவும்';

  @override
  String get reportSubmittedThankYou =>
      'புகார் சமர்ப்பிக்கப்பட்டது. விமர்சனங்களை நம்பகமானதாக வைத்திருக்க உதவியதற்கு நன்றி.';

  @override
  String get couldNotSubmitReport =>
      'புகாரை சமர்ப்பிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get deletePlace => 'இடத்தை நீக்கு';

  @override
  String get deletePlaceConfirmTitle => 'இந்த இடத்தை நீக்கவா?';

  @override
  String get deletePlaceConfirmBody =>
      'இது இடத்தையும் அதன் அனைத்து விமர்சனங்களையும் நிரந்தரமாக அகற்றும். இதை மீட்க முடியாது.';

  @override
  String get couldNotDeletePlace =>
      'இடத்தை நீக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get moderation => 'நடத்தை மேற்பார்வை';

  @override
  String get noOpenReports => 'திறந்த புகார்கள் இல்லை.';

  @override
  String get couldNotLoadReports => 'புகார்களை ஏற்ற முடியவில்லை.';

  @override
  String get deleteReview => 'விமர்சனத்தை நீக்கு';

  @override
  String get dismiss => 'நிராகரி';

  @override
  String reviewIdLabel(String id) {
    return 'விமர்சனம் $id';
  }

  @override
  String get photoComingSoon => 'புகைப்படம் விரைவில்';

  @override
  String photoBy(String author) {
    return 'புகைப்படம்: $author';
  }

  @override
  String get photoCredits => 'புகைப்பட நன்றி';

  @override
  String get photoCreditsIntro =>
      'இடங்களின் புகைப்படங்கள் அவற்றின் உரிமங்களின் கீழ் பயன்படுத்தப்படுகின்றன. மூலத்தையும் உரிமத்தையும் காண ஒரு புகைப்படத்தைத் தட்டவும்.';

  @override
  String get photoLicence => 'உரிமம்';

  @override
  String get photoSource => 'மூலம்';

  @override
  String get copyCredit => 'நன்றிக் குறிப்பை நகலெடு';

  @override
  String get creditCopied => 'நகலெடுக்கப்பட்டது';

  @override
  String get noPhotoCredits => 'இன்னும் புகைப்படங்கள் இல்லை.';

  @override
  String homeKickerNear(String weekday, String district) {
    return '$weekday · $district';
  }

  @override
  String get exploreByMood => 'மனநிலைக்கேற்ப ஆராயுங்கள்';

  @override
  String get topRatedOnTheIsland => 'தீவில் அதிக மதிப்பீடு பெற்றவை';

  @override
  String get nearYou => 'உங்களுக்கு அருகில்';

  @override
  String get nearYouLocationTitle => 'உங்களுக்கு அருகில் உள்ளவற்றைப் பாருங்கள்';

  @override
  String get nearYouLocationBody =>
      'உண்மையான தூரங்களையும் உங்களுக்கு அருகிலுள்ள இடங்களையும் காண இருப்பிடத்தை இயக்கவும்.';

  @override
  String get turnOnLocation => 'இருப்பிடத்தை இயக்கவும்';

  @override
  String get recentSearches => 'சமீபத்திய தேடல்கள்';

  @override
  String get popularRightNow => 'இப்போது பிரபலமானவை';

  @override
  String get clearRecentSearches => 'அழி';

  @override
  String nMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பொருத்தங்கள்',
      one: '1 பொருத்தம்',
    );
    return '$_temp0';
  }

  @override
  String get noPlacesMatchFilters =>
      'இந்த வடிப்பான்களுக்குப் பொருந்தும் இடங்கள் இல்லை.';

  @override
  String get resetFilters => 'வடிப்பான்களை மீட்டமை';

  @override
  String get sortRating => 'மதிப்பீடு';

  @override
  String get sortNearest => 'அருகிலுள்ளவை';

  @override
  String get showAllCategories => 'அனைத்து வகைகளையும் காட்டு';

  @override
  String get oneReview => '1 விமர்சனம்';

  @override
  String get readMore => 'மேலும் படிக்க';

  @override
  String get showLess => 'குறைவாகக் காட்டு';

  @override
  String get reportSheetBody =>
      'என்ன தவறு என்று சொல்லுங்கள். ஒவ்வொரு புகாரையும் ஒரு மதிப்பீட்டாளர் பார்க்கிறார்.';

  @override
  String photoNofM(int index, int count) {
    return '$count இல் $indexவது புகைப்படம்';
  }

  @override
  String get close => 'மூடு';

  @override
  String get tryAgain => 'மீண்டும் முயலவும்';

  @override
  String get goBack => 'பின் செல்';

  @override
  String get signInToSave => 'இடங்களைச் சேமிக்க உள்நுழையவும்.';

  @override
  String get couldNotUpdateSaved =>
      'சேமித்தவற்றைப் புதுப்பிக்க முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String get savePlace => 'இடத்தைச் சேமி';

  @override
  String get removeFromSaved => 'சேமித்தவற்றிலிருந்து நீக்கு';

  @override
  String get about => 'பற்றி';

  @override
  String get details => 'விவரங்கள்';

  @override
  String get location => 'இருப்பிடம்';

  @override
  String get openInMaps => 'வரைபடத்தில் திற';

  @override
  String get couldNotOpenMaps => 'வரைபடச் செயலியைத் திறக்க முடியவில்லை.';

  @override
  String get directions => 'வழிகள்';

  @override
  String get ratingWord1 => 'மோசம்';

  @override
  String get ratingWord2 => 'பரவாயில்லை';

  @override
  String get ratingWord3 => 'நன்று';

  @override
  String get ratingWord4 => 'மிக நன்று';

  @override
  String get ratingWord5 => 'அருமை';

  @override
  String nStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நட்சத்திரங்கள்',
      one: '1 நட்சத்திரம்',
    );
    return '$_temp0';
  }

  @override
  String get howWasIt => 'எப்படி இருந்தது?';

  @override
  String get change => 'மாற்று';

  @override
  String get addPhotos => 'புகைப்படங்களைச் சேர்';

  @override
  String get signInToAddPhotos =>
      'உங்கள் மதிப்புரையில் புகைப்படங்களைச் சேர்க்க உள்நுழையவும்.';

  @override
  String get removePhoto => 'புகைப்படத்தை நீக்கு';

  @override
  String nMoreCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இன்னும் $count எழுத்துகள் தேவை',
      one: 'இன்னும் 1 எழுத்து தேவை',
    );
    return '$_temp0';
  }

  @override
  String get readyToPost => 'வெளியிடத் தயார்.';

  @override
  String get couldNotPostReview =>
      'உங்கள் மதிப்புரையை வெளியிட முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get alreadyReviewedPlace =>
      'இந்த இடத்திற்கு நீங்கள் ஏற்கனவே மதிப்புரை எழுதியுள்ளீர்கள்.';

  @override
  String get writeAnother => 'இன்னொன்றை எழுது';

  @override
  String yourPointsAndRank(int points, int rank) {
    return 'உங்களிடம் $points புள்ளிகள் உள்ளன, தரவரிசை #$rank.';
  }

  @override
  String get points => 'புள்ளிகள்';

  @override
  String get yourRank => 'உங்கள் தரவரிசை';

  @override
  String get searchPlaces => 'இடங்களைத் தேடு';

  @override
  String stepNofM(int index, int count) {
    return '$count இல் படி $index';
  }

  @override
  String get next => 'அடுத்து';

  @override
  String get back => 'பின்';

  @override
  String get skip => 'தவிர்';

  @override
  String get savedEmptyTitle => 'இன்னும் எதுவும் சேமிக்கப்படவில்லை';

  @override
  String get savedEmptyBody =>
      'எந்த இடத்திலும் உள்ள புத்தகக்குறியைத் தட்டி இங்கே வைத்திருங்கள்.';

  @override
  String get explorePlaces => 'இடங்களை ஆராயுங்கள்';

  @override
  String get couldNotLoadSaved => 'நீங்கள் சேமித்த இடங்களை ஏற்ற முடியவில்லை.';

  @override
  String placeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count இடங்கள்',
      one: '1 இடம்',
    );
    return '$_temp0';
  }

  @override
  String get rank => 'தரவரிசை';

  @override
  String get explored => 'ஆராய்ந்தவை';

  @override
  String categoriesExplored(int count, int total) {
    return '$total வகைகளில் $count';
  }

  @override
  String get notYetExplored => 'இன்னும் ஆராயப்படவில்லை';

  @override
  String nReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மதிப்புரைகள்',
      one: '1 மதிப்புரை',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get signOutConfirmTitle => 'வெளியேறவா?';

  @override
  String get signOutConfirmBody =>
      'உங்கள் மின்னஞ்சல் மற்றும் கடவுச்சொல்லுடன் எப்போது வேண்டுமானாலும் மீண்டும் உள்நுழையலாம்.';

  @override
  String get topReviewers => 'சிறந்த மதிப்பாய்வாளர்கள்';

  @override
  String movedUp(int count) {
    return 'நேற்றிலிருந்து $count மேலே';
  }

  @override
  String movedDown(int count) {
    return 'நேற்றிலிருந்து $count கீழே';
  }

  @override
  String rankNumber(int rank) {
    return 'தரவரிசை $rank';
  }

  @override
  String get signIn => 'உள்நுழை';

  @override
  String get register => 'பதிவு செய்';

  @override
  String get showPassword => 'கடவுச்சொல்லைக் காட்டு';

  @override
  String get hidePassword => 'கடவுச்சொல்லை மறை';

  @override
  String get resetPasswordBody =>
      'நீங்கள் பதிவுசெய்த மின்னஞ்சலை உள்ளிடுங்கள்; மீட்டமைப்பு இணைப்பை அனுப்புகிறோம்.';

  @override
  String get setNewPasswordBody =>
      'குறைந்தது 6 எழுத்துகள் கொண்ட புதிய கடவுச்சொல்லைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get mapIsland => 'தீவு';

  @override
  String get mapStreets => 'தெருக்கள்';

  @override
  String get showWholeIsland => 'முழுத் தீவையும் காட்டு';

  @override
  String get myLocation => 'என் இருப்பிடம்';

  @override
  String get noPlacesInCategory => 'இங்கு இன்னும் இடங்கள் இல்லை.';

  @override
  String get placeBasics => 'அடிப்படை விவரங்கள்';

  @override
  String get moderationEmptyBody => 'சமூகத்தின் புகார்கள் இங்கே தோன்றும்.';

  @override
  String get deleteReviewConfirmTitle => 'இந்த மதிப்புரையை நீக்கவா?';

  @override
  String get deleteReviewConfirmBody =>
      'மதிப்புரையும் அதன் படங்களும் அனைவருக்கும் நீக்கப்படும். இதை மீட்க முடியாது.';

  @override
  String get couldNotResolveReport =>
      'புகாரைப் புதுப்பிக்க முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String get reportedReview => 'புகாரளிக்கப்பட்ட மதிப்புரை';

  @override
  String get reviewNoLongerAvailable => 'இந்த மதிப்புரை இனி கிடைக்காது.';

  @override
  String nOpenReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count திறந்த புகார்கள்',
      one: '1 திறந்த புகார்',
    );
    return '$_temp0';
  }

  @override
  String get newPlace => 'புதியது';

  @override
  String get notYetRated => 'இன்னும் மதிப்பிடப்படவில்லை';

  @override
  String get notYetRatedBody =>
      'இந்த இடத்தை இதுவரை யாரும் மதிப்பாய்வு செய்யவில்லை. உங்கள் மதிப்பீடே முதலாவதாக இருக்கும்.';

  @override
  String get notOnLeaderboardYet =>
      'நீங்கள் இன்னும் பட்டியலில் இல்லை. உங்கள் முதல் புள்ளிகளைப் பெற ஒரு மதிப்புரையை இடுங்கள்.';

  @override
  String get listedBy => 'பட்டியலிட்டவர்';

  @override
  String get aFellowTraveller => 'ஒரு சக பயணி';
}
