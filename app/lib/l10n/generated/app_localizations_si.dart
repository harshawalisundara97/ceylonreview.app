// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Sinhala Sinhalese (`si`).
class AppLocalizationsSi extends AppLocalizations {
  AppLocalizationsSi([String locale = 'si']) : super(locale);

  @override
  String get appTitle => 'Ceylon Review';

  @override
  String get tagline => 'දිවයින පුරා ඔබ ප්‍රිය කරන ස්ථාන';

  @override
  String get navHome => 'මුල් පිටුව';

  @override
  String get navMap => 'සිතියම';

  @override
  String get navRanks => 'ශ්‍රේණි';

  @override
  String get navPost => 'පළ කරන්න';

  @override
  String get navFeed => 'ෆීඩ්';

  @override
  String get navProfile => 'ඔබ';

  @override
  String get navSaved => 'සුරැකි';

  @override
  String get name => 'නම';

  @override
  String get email => 'විද්‍යුත් තැපෑල';

  @override
  String get password => 'මුරපදය';

  @override
  String get enterYourName => 'ඔබේ නම ඇතුළත් කරන්න';

  @override
  String get enterValidEmail => 'වලංගු විද්‍යුත් තැපෑලක් ඇතුළත් කරන්න';

  @override
  String get passwordMin6 => 'මුරපදය අවම වශයෙන් අක්ෂර 6ක් විය යුතුය';

  @override
  String get explore => 'ගවේෂණය කරන්න';

  @override
  String get createAccount => 'ගිණුමක් සාදන්න';

  @override
  String get alreadyHaveAccountSignIn => 'දැනටමත් ගිණුමක් තිබේද? පුරන්න';

  @override
  String get newHereCreateAccount => 'අලුත්ද? ගිණුමක් සාදන්න';

  @override
  String get forgotPassword => 'මුරපදය අමතකද?';

  @override
  String get accountCreatedCheckEmail =>
      'ගිණුම සෑදුවා! තහවුරු කිරීමට ඔබේ විද්‍යුත් තැපෑල බලා, පසුව පුරන්න.';

  @override
  String get genericConnectionError =>
      'යමක් වැරදුණා. සම්බන්ධතාවය පරීක්ෂා කර නැවත උත්සාහ කරන්න.';

  @override
  String get resetYourPassword => 'මුරපදය යළි සකසන්න';

  @override
  String get sendResetLink => 'යළි සැකසීමේ සබැඳිය යවන්න';

  @override
  String get cancel => 'අවලංගු කරන්න';

  @override
  String get checkYourEmail => 'ඔබේ විද්‍යුත් තැපෑල බලන්න';

  @override
  String resetLinkSent(String email) {
    return '$email සඳහා ගිණුමක් තිබේ නම්, යළි සැකසීමේ සබැඳියක් එවා ඇත.';
  }

  @override
  String get done => 'හරි';

  @override
  String get setNewPassword => 'නව මුරපදයක් සකසන්න';

  @override
  String get newPassword => 'නව මුරපදය';

  @override
  String get confirmPassword => 'මුරපදය තහවුරු කරන්න';

  @override
  String get passwordsDontMatch => 'මුරපද නොගැලපේ';

  @override
  String get updatePassword => 'මුරපදය යාවත්කාලීන කරන්න';

  @override
  String get couldNotUpdatePassword =>
      'මුරපදය යාවත්කාලීන කළ නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get discoverSriLanka => 'ශ්‍රී ලංකාව සොයා යන්න';

  @override
  String get ayubowan => 'ආයුබෝවන්!';

  @override
  String ayubowanUser(String name) {
    return 'ආයුබෝවන්, $name!';
  }

  @override
  String get whereToNext => 'ශ්‍රී ලංකාවේ ඊළඟට කොහෙද?';

  @override
  String get searchHint => 'වෙරළ, කොත්තු, දිය ඇල්ල…';

  @override
  String homeKicker(String weekday) {
    return '$weekday · ශ්‍රී ලංකාව';
  }

  @override
  String homeGreeting(String name) {
    return 'ආයුබෝවන්, $name — අද කොහෙද?';
  }

  @override
  String get homeGreetingGuest => 'අද කොහෙද?';

  @override
  String get trendingThisWeek => 'මේ සතියේ ජනප්‍රිය';

  @override
  String get couldNotLoadPlaces => 'ස්ථාන පූරණය කළ නොහැකි විය.';

  @override
  String get pullToRefreshError => 'යමක් වැරදුණා. නැවුම් කිරීමට පහළට අදින්න.';

  @override
  String noPlacesFound(String query) {
    return '\"$query\" සඳහා ස්ථාන හමු නොවීය';
  }

  @override
  String get community => 'ප්‍රජාව';

  @override
  String get filters => 'පෙරහන්';

  @override
  String get sortBy => 'අනුපිළිවෙල';

  @override
  String get price => 'මිල';

  @override
  String get priceLevel => 'මිල මට්ටම';

  @override
  String get openNow => 'දැන් විවෘතයි';

  @override
  String get closed => 'වසා ඇත';

  @override
  String opensTime(String time) {
    return '$time ට විවෘත වේ';
  }

  @override
  String closesTime(String time) {
    return '$time ට වැසේ';
  }

  @override
  String get reset => 'යළි සකසන්න';

  @override
  String get apply => 'යොදන්න';

  @override
  String get reviews => 'සමාලෝචන';

  @override
  String get photos => 'ඡායාරූප';

  @override
  String get travellerPhotos => 'සංචාරකයන්ගේ ඡායාරූප';

  @override
  String get whatPeopleSaid => 'අය කීවේ මොකක්ද';

  @override
  String get mostHelpful => 'වඩාත් ප්‍රයෝජනවත්';

  @override
  String get share => 'බෙදාගන්න';

  @override
  String get hours => 'වේලාවන්';

  @override
  String get getDirections => 'මාර්ග උපදෙස්';

  @override
  String get directionsOpenInMapTab =>
      'මාර්ග උපදෙස් සිතියම් පටිත්තෙන් විවෘත වේ.';

  @override
  String get writeAReview => 'සමාලෝචනයක් ලියන්න';

  @override
  String get couldNotLoadThisPlace => 'මෙම ස්ථානය පූරණය කළ නොහැකි විය.';

  @override
  String get couldNotLoadReviews => 'සමාලෝචන පූරණය කළ නොහැකි විය.';

  @override
  String get noReviewsYetBeFirst =>
      'තවම සමාලෝචන නැත — ඔබේ සංචාරය බෙදාගන්නා පළමුවැන්නා වන්න!';

  @override
  String nReviews(String count) {
    return 'සමාලෝචන $count';
  }

  @override
  String youRated(String rating) {
    return 'ඔබ: $rating★';
  }

  @override
  String get viewPlace => 'ස්ථානය බලන්න';

  @override
  String get place => 'ස්ථානය';

  @override
  String get chooseAPlace => 'ස්ථානයක් තෝරන්න';

  @override
  String get chooseAPlaceToReview => 'සමාලෝචනය කිරීමට ස්ථානයක් තෝරන්න.';

  @override
  String get yourRating => 'ඔබේ ශ්‍රේණිගත කිරීම';

  @override
  String get tapStarsToRate => 'ඔබේ සංචාරය ශ්‍රේණිගත කිරීමට තරු ස්පර්ශ කරන්න.';

  @override
  String get yourReview => 'ඔබේ සමාලෝචනය';

  @override
  String get shareWhatYouLoved =>
      'ඔබ ප්‍රිය කළ දේ බෙදාගන්න — කෑම, දර්ශන, පිළිගැනීම…';

  @override
  String get tellUsMore => 'තව ටිකක් කියන්න — අවම වශයෙන් අක්ෂර 10ක්.';

  @override
  String get addPhotosOptional =>
      'ඡායාරූප එක් කරන්න (අත්‍යවශ්‍ය නොවේ, උපරිම 3)';

  @override
  String get camera => 'කැමරාව';

  @override
  String get gallery => 'ගැලරිය';

  @override
  String get postReview => 'සමාලෝචනය පළ කරන්න';

  @override
  String get reviewPostedThankYou => 'සමාලෝචනය පළ විය. ස්තූතියි!';

  @override
  String get thisPlaceNoLongerExists => 'මෙම ස්ථානය තවදුරටත් නොපවතී.';

  @override
  String get addAPlace => 'ස්ථානයක් එක් කරන්න';

  @override
  String get addPlace => 'ස්ථානය එක් කරන්න';

  @override
  String get nameRequired => 'නම අවශ්‍යයි';

  @override
  String get category => 'වර්ගය';

  @override
  String get pickACategory => 'වර්ගයක් තෝරන්න.';

  @override
  String get district => 'දිස්ත්‍රික්කය';

  @override
  String get chooseADistrict => 'දිස්ත්‍රික්කයක් තෝරන්න';

  @override
  String get districtRequired => 'දිස්ත්‍රික්කය අවශ්‍යයි';

  @override
  String get descriptionOptional => 'විස්තරය (අත්‍යවශ්‍ය නොවේ)';

  @override
  String get photoOptional => 'ඡායාරූපය (අත්‍යවශ්‍ය නොවේ)';

  @override
  String get locationTapMap =>
      'පිහිටීම — සිතියම ස්පර්ශ කරන්න හෝ ඔබේ පිහිටීම භාවිතා කරන්න';

  @override
  String get searchTownOrLandmark => 'නගරයක් හෝ ස්ථානයක් සොයන්න';

  @override
  String get searchExampleHint => 'උදා: ඇල්ල, ගාලු කොටුව';

  @override
  String get useMyCurrentLocation => 'මගේ වත්මන් පිහිටීම භාවිතා කරන්න';

  @override
  String get enableLocationToUse =>
      'ඔබේ පිහිටීම භාවිතා කිරීමට ස්ථාන සේවාව සක්‍රීය කරන්න.';

  @override
  String get dropAPin => 'පිහිටීම සඳහා පින් එකක් තබන්න.';

  @override
  String get openingHoursOptional => 'විවෘත වේලාවන් (අත්‍යවශ්‍ය නොවේ)';

  @override
  String get opensAt => 'විවෘත වන වේලාව';

  @override
  String get closesAt => 'වැසෙන වේලාව';

  @override
  String get couldNotAddPlace => 'ස්ථානය එක් කළ නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get leaderboard => 'ප්‍රමුඛ ලැයිස්තුව';

  @override
  String get couldNotLoadLeaderboard =>
      'ප්‍රමුඛ ලැයිස්තුව පූරණය කළ නොහැකි විය.';

  @override
  String nPts(String points) {
    return 'ලකුණු $points';
  }

  @override
  String ptsToReach(String points, String rank) {
    return '#$rank වෙත ළඟා වීමට ලකුණු $points';
  }

  @override
  String get language => 'භාෂාව';

  @override
  String get systemDefault => 'පද්ධති නිතිය';

  @override
  String get yourReviews => 'ඔබේ සමාලෝචන';

  @override
  String get yourFavorites => 'ඔබේ ප්‍රියතම';

  @override
  String get couldNotLoadYourReviews => 'ඔබේ සමාලෝචන පූරණය කළ නොහැකි විය.';

  @override
  String get couldNotLoadYourFavorites => 'ඔබේ ප්‍රියතම පූරණය කළ නොහැකි විය.';

  @override
  String get noReviewsYetVisit =>
      'තවම සමාලෝචන නැත. ස්ථානයකට ගොස් ඔබේ අත්දැකීම බෙදාගන්න!';

  @override
  String get signOut => 'වරන්න';

  @override
  String get map => 'සිතියම';

  @override
  String get search => 'සොයන්න';

  @override
  String get comingSoon => 'ඉක්මනින් එනවා.';

  @override
  String get couldNotLoadMap => 'සිතියම පූරණය කළ නොහැකි විය.';

  @override
  String get categoryAll => 'සියල්ල';

  @override
  String get categoryAllPlaces => 'සියලු ස්ථාන';

  @override
  String get categoryFood => 'කෑම';

  @override
  String get categoryNature => 'සොබාදහම';

  @override
  String get categoryBeaches => 'වෙරළ';

  @override
  String get categoryHotels => 'හෝටල්';

  @override
  String get categoryTemples => 'පන්සල්';

  @override
  String get categoryShopping => 'සාප්පු';

  @override
  String nPlaces(String count) {
    return 'ස්ථාන $count';
  }

  @override
  String get categoryBlurbAll => 'දිවයින පුරා සංචාරකයින් ඇගයූ සියලු ස්ථාන.';

  @override
  String get categoryBlurbFood => 'බත් සහ කරි, කොත්තු කඩ සහ මුහුදු ආහාර.';

  @override
  String get categoryBlurbNature => 'වැසි වනාන්තර, දිය ඇලි සහ කඳුකර මං.';

  @override
  String get categoryBlurbBeaches => 'රන්වන් වෙරළ, රළ සහ නිසංසල බොක්ක.';

  @override
  String get categoryBlurbHotels =>
      'වෙරළ කැබානා සිට කඳුකර බංගලා දක්වා නවාතැන්.';

  @override
  String get categoryBlurbTemples => 'පුරාණ ස්තූප, ගුහා විහාර සහ පූජනීය ස්ථාන.';

  @override
  String get categoryBlurbShopping => 'වෙළඳපොළ, බුටීක් සහ අත්කම් නිෂ්පාදන.';

  @override
  String get placesYoullLove => 'ඔබ ප්‍රිය කරන ස්ථාන';

  @override
  String get exploreSriLanka => 'ශ්‍රී ලංකාව ගවේෂණය කරන්න';

  @override
  String get cantFindAddPlace => 'සොයාගත නොහැකිද? මෙම ස්ථානය එක් කරන්න';

  @override
  String get locationAccessSortByDistance =>
      'දුර අනුව අනුපිළිවෙල කිරීමට ස්ථාන ප්‍රවේශය සක්‍රීය කරන්න.';

  @override
  String noResultsFoundForQuery(String query) {
    return '\"$query\" සඳහා ප්‍රතිඵල හමු නොවීය.';
  }

  @override
  String get searchFailedCheckConnection =>
      'සෙවීම අසාර්ථක විය — සම්බන්ධතාවය පරීක්ෂා කරන්න.';

  @override
  String get leaderboardEmptyState => 'ප්‍රථම වරට සමාලෝචනයක් පළ කර #1 ලබාගන්න!';

  @override
  String get you => 'ඔබ';

  @override
  String get noFavoritesYetTapHeart =>
      'තවම ප්‍රියතම නැත. ඔබ ප්‍රිය කරන ස්ථානයක හදවත ස්පර්ශ කරන්න!';

  @override
  String get aPlace => 'ස්ථානයක්';

  @override
  String get reportReview => 'වාර්තා කරන්න';

  @override
  String get reportThisReview => 'මෙම සමාලෝචනය වාර්තා කරන්න';

  @override
  String get reportReasonSpam => 'ස්පෑම්';

  @override
  String get reportReasonInappropriate => 'නුසුදුසුයි';

  @override
  String get reportReasonFake => 'ව්‍යාජ හෝ නොමඟ යවන';

  @override
  String get reportReasonOther => 'වෙනත්';

  @override
  String get reportNoteOptional => 'අමතර විස්තර (අත්‍යවශ්‍ය නොවේ)';

  @override
  String get submitReport => 'වාර්තාව යවන්න';

  @override
  String get reportSubmittedThankYou =>
      'වාර්තාව යවන ලදී. සමාලෝචන විශ්වාසදායක තබා ගැනීමට උදව් කිරීම ගැන ස්තූතියි.';

  @override
  String get couldNotSubmitReport =>
      'වාර්තාව යැවිය නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get deletePlace => 'ස්ථානය මකන්න';

  @override
  String get deletePlaceConfirmTitle => 'මෙම ස්ථානය මකන්නද?';

  @override
  String get deletePlaceConfirmBody =>
      'මෙය ස්ථානය සහ එහි සියලුම සමාලෝචන ස්ථිරවම ඉවත් කරයි. මෙය ආපසු හැරවිය නොහැක.';

  @override
  String get couldNotDeletePlace =>
      'ස්ථානය මකා දැමිය නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get moderation => 'මධ්‍යස්ථභාවකරණය';

  @override
  String get noOpenReports => 'විවෘත වාර්තා නැත.';

  @override
  String get couldNotLoadReports => 'වාර්තා පූරණය කළ නොහැකි විය.';

  @override
  String get deleteReview => 'සමාලෝචනය මකන්න';

  @override
  String get dismiss => 'ඉවත් කරන්න';

  @override
  String reviewIdLabel(String id) {
    return 'සමාලෝචනය $id';
  }

  @override
  String get photoComingSoon => 'ඡායාරූපය ඉක්මනින්';

  @override
  String photoBy(String author) {
    return 'ඡායාරූපය: $author';
  }

  @override
  String get photoCredits => 'ඡායාරූප කර්තෘත්වය';

  @override
  String get photoCreditsIntro =>
      'ස්ථාන ඡායාරූප ඒවායේ බලපත්‍ර යටතේ භාවිත කෙරේ. මූලාශ්‍රය සහ බලපත්‍රය බැලීමට ඡායාරූපයක් තට්ටු කරන්න.';

  @override
  String get photoLicence => 'බලපත්‍රය';

  @override
  String get photoSource => 'මූලාශ්‍රය';

  @override
  String get copyCredit => 'කර්තෘත්වය පිටපත් කරන්න';

  @override
  String get creditCopied => 'පිටපත් කළා';

  @override
  String get noPhotoCredits => 'තවම ඡායාරූප නැත.';

  @override
  String homeKickerNear(String weekday, String district) {
    return '$weekday · $district';
  }

  @override
  String get exploreByMood => 'මනෝභාවය අනුව ගවේෂණය කරන්න';

  @override
  String get topRatedOnTheIsland => 'දිවයිනේ ඉහළම ශ්‍රේණිගත';

  @override
  String get nearYou => 'ඔබ අසල';

  @override
  String get nearYouLocationTitle => 'ඔබ අසල ඇති දේ බලන්න';

  @override
  String get nearYouLocationBody =>
      'සැබෑ දුර සහ ඔබට ආසන්නම ස්ථාන බැලීමට ස්ථානය සක්‍රිය කරන්න.';

  @override
  String get turnOnLocation => 'ස්ථානය සක්‍රිය කරන්න';

  @override
  String get recentSearches => 'මෑත සෙවීම්';

  @override
  String get popularRightNow => 'දැන් ජනප්‍රිය';

  @override
  String get clearRecentSearches => 'මකන්න';

  @override
  String nMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ගැළපීම් $count',
      one: 'ගැළපීම් 1',
    );
    return '$_temp0';
  }

  @override
  String get noPlacesMatchFilters => 'මෙම පෙරහන්වලට ගැළපෙන ස්ථාන නැත.';

  @override
  String get resetFilters => 'පෙරහන් යළි සකසන්න';

  @override
  String get sortRating => 'ශ්‍රේණිගත කිරීම';

  @override
  String get sortNearest => 'ආසන්නම';

  @override
  String get showAllCategories => 'සියලු ප්‍රවර්ග පෙන්වන්න';

  @override
  String get oneReview => 'සමාලෝචන 1';

  @override
  String get readMore => 'තවත් කියවන්න';

  @override
  String get showLess => 'අඩුවෙන් පෙන්වන්න';

  @override
  String get reportSheetBody =>
      'ගැටලුව කුමක්දැයි අපට කියන්න. සෑම වාර්තාවක්ම පරිපාලකයෙකු සමාලෝචනය කරයි.';

  @override
  String photoNofM(int index, int count) {
    return 'ඡායාරූප $count න් $index වැන්න';
  }

  @override
  String get close => 'වසන්න';

  @override
  String get tryAgain => 'නැවත උත්සාහ කරන්න';

  @override
  String get goBack => 'ආපසු යන්න';

  @override
  String get signInToSave => 'ස්ථාන සුරැකීමට පුරනය වන්න.';

  @override
  String get couldNotUpdateSaved =>
      'සුරැකි ලැයිස්තුව යාවත්කාලීන කළ නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get savePlace => 'ස්ථානය සුරකින්න';

  @override
  String get removeFromSaved => 'සුරැකි ලැයිස්තුවෙන් ඉවත් කරන්න';

  @override
  String get about => 'විස්තරය';

  @override
  String get details => 'තොරතුරු';

  @override
  String get location => 'ස්ථානය';

  @override
  String get openInMaps => 'සිතියමේ විවෘත කරන්න';

  @override
  String get couldNotOpenMaps => 'සිතියම් යෙදුමක් විවෘත කළ නොහැකි විය.';

  @override
  String get directions => 'මඟ පෙන්වීම';

  @override
  String get ratingWord1 => 'දුර්වලයි';

  @override
  String get ratingWord2 => 'සාමාන්‍යයි';

  @override
  String get ratingWord3 => 'හොඳයි';

  @override
  String get ratingWord4 => 'ඉතා හොඳයි';

  @override
  String get ratingWord5 => 'විශිෂ්ටයි';

  @override
  String nStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'තරු $count',
      one: 'තරු 1',
    );
    return '$_temp0';
  }

  @override
  String get howWasIt => 'එය කෙසේද?';

  @override
  String get change => 'වෙනස් කරන්න';

  @override
  String get addPhotos => 'ඡායාරූප එක් කරන්න';

  @override
  String get signInToAddPhotos =>
      'ඔබේ සමාලෝචනයට ඡායාරූප එක් කිරීමට පුරනය වන්න.';

  @override
  String get removePhoto => 'ඡායාරූපය ඉවත් කරන්න';

  @override
  String nMoreCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'තවත් අකුරු $count ක් අවශ්‍යයි',
      one: 'තවත් අකුරක් අවශ්‍යයි',
    );
    return '$_temp0';
  }

  @override
  String get readyToPost => 'පළ කිරීමට සූදානම්.';

  @override
  String get couldNotPostReview =>
      'ඔබේ සමාලෝචනය පළ කළ නොහැකි විය. සම්බන්ධතාවය පරීක්ෂා කර නැවත උත්සාහ කරන්න.';

  @override
  String get alreadyReviewedPlace => 'ඔබ දැනටමත් මෙම ස්ථානය සමාලෝචනය කර ඇත.';

  @override
  String get writeAnother => 'තවත් එකක් ලියන්න';

  @override
  String yourPointsAndRank(int points, int rank) {
    return 'ඔබට ලකුණු $points ක් ඇති අතර ශ්‍රේණිය #$rank වේ.';
  }

  @override
  String get points => 'ලකුණු';

  @override
  String get yourRank => 'ඔබේ ශ්‍රේණිය';

  @override
  String get searchPlaces => 'ස්ථාන සොයන්න';

  @override
  String stepNofM(int index, int count) {
    return 'පියවර $count න් $index';
  }

  @override
  String get next => 'ඊළඟ';

  @override
  String get back => 'ආපසු';

  @override
  String get skip => 'මඟ හරින්න';

  @override
  String get savedEmptyTitle => 'තවම කිසිවක් සුරැක නැත';

  @override
  String get savedEmptyBody =>
      'ඕනෑම ස්ථානයක පිටු සලකුණ තට්ටු කර එය මෙහි තබා ගන්න.';

  @override
  String get explorePlaces => 'ස්ථාන ගවේෂණය කරන්න';

  @override
  String get couldNotLoadSaved => 'ඔබ සුරැකි ස්ථාන පූරණය කළ නොහැකි විය.';

  @override
  String placeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ස්ථාන $count',
      one: 'ස්ථාන 1',
    );
    return '$_temp0';
  }

  @override
  String get rank => 'ශ්‍රේණිය';

  @override
  String get explored => 'ගවේෂණය කළ';

  @override
  String categoriesExplored(int count, int total) {
    return 'කාණ්ඩ $total න් $count';
  }

  @override
  String get notYetExplored => 'තවම ගවේෂණය කර නැත';

  @override
  String nReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'සමාලෝචන $count',
      one: 'සමාලෝචන 1',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'සැකසුම්';

  @override
  String get signOutConfirmTitle => 'වරනය වන්නද?';

  @override
  String get signOutConfirmBody =>
      'ඔබේ ඊමේල් සහ මුරපදය සමඟ ඕනෑම වේලාවක නැවත පුරනය විය හැක.';

  @override
  String get topReviewers => 'ප්‍රමුඛ සමාලෝචකයින්';

  @override
  String movedUp(int count) {
    return 'ඊයේ සිට $count කින් ඉහළට';
  }

  @override
  String movedDown(int count) {
    return 'ඊයේ සිට $count කින් පහළට';
  }

  @override
  String rankNumber(int rank) {
    return 'ශ්‍රේණිය $rank';
  }

  @override
  String get signIn => 'පුරනය වන්න';

  @override
  String get register => 'ලියාපදිංචි වන්න';

  @override
  String get showPassword => 'මුරපදය පෙන්වන්න';

  @override
  String get hidePassword => 'මුරපදය සඟවන්න';

  @override
  String get resetPasswordBody =>
      'ඔබ ලියාපදිංචි වූ ඊමේල් ලිපිනය ඇතුළත් කරන්න, අපි යළි පිහිටුවීමේ සබැඳියක් එවන්නෙමු.';

  @override
  String get setNewPasswordBody => 'අවම වශයෙන් අකුරු 6 ක නව මුරපදයක් තෝරන්න.';

  @override
  String get mapIsland => 'දිවයින';

  @override
  String get mapStreets => 'වීදි';

  @override
  String get showWholeIsland => 'මුළු දිවයිනම පෙන්වන්න';

  @override
  String get myLocation => 'මගේ ස්ථානය';

  @override
  String get noPlacesInCategory => 'මෙහි තවම ස්ථාන නැත.';

  @override
  String get placeBasics => 'මූලික තොරතුරු';

  @override
  String get moderationEmptyBody => 'ප්‍රජාවේ වාර්තා මෙහි දිස් වේ.';

  @override
  String get deleteReviewConfirmTitle => 'මෙම සමාලෝචනය මකන්නද?';

  @override
  String get deleteReviewConfirmBody =>
      'සමාලෝචනය සහ එහි ඡායාරූප සියලු දෙනාටම ඉවත් වේ. මෙය අහෝසි කළ නොහැක.';

  @override
  String get couldNotResolveReport =>
      'වාර්තාව යාවත්කාලීන කළ නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get reportedReview => 'වාර්තා කළ සමාලෝචනය';

  @override
  String get reviewNoLongerAvailable => 'මෙම සමාලෝචනය තවදුරටත් නොමැත.';

  @override
  String nOpenReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'විවෘත වාර්තා $count',
      one: 'විවෘත වාර්තා 1',
    );
    return '$_temp0';
  }

  @override
  String get newPlace => 'නව';

  @override
  String get notYetRated => 'තවම ශ්‍රේණිගත කර නැත';

  @override
  String get notYetRatedBody =>
      'මෙම ස්ථානය ගැන තවම කිසිවෙක් සමාලෝචනය කර නැත. ඔබේ ශ්‍රේණිගත කිරීම පළමුවැන්න වනු ඇත.';

  @override
  String get notOnLeaderboardYet =>
      'ඔබ තවම පුවරුවේ නැත. ඔබේ පළමු ලකුණු ලබා ගැනීමට සමාලෝචනයක් පළ කරන්න.';

  @override
  String get listedBy => 'ලැයිස්තුගත කළේ';

  @override
  String get aFellowTraveller => 'සංචාරකයෙක්';
}
