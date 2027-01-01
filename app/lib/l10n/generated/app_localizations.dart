import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
    Locale('ta')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Ceylon Review'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Places you\'ll love, across the island'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navRanks.
  ///
  /// In en, this message translates to:
  /// **'Ranks'**
  String get navRanks;

  /// No description provided for @navPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get navPost;

  /// No description provided for @navFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeed;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get navProfile;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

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

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @passwordMin6.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMin6;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccountSignIn;

  /// No description provided for @newHereCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get newHereCreateAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @accountCreatedCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Account created! Check your email to confirm, then sign in.'**
  String get accountCreatedCheckEmail;

  /// No description provided for @genericConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your connection and try again.'**
  String get genericConnectionError;

  /// No description provided for @resetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetYourPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkYourEmail;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a reset link is on its way.'**
  String resetLinkSent(String email);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get setNewPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// No description provided for @couldNotUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Could not update your password. Try again.'**
  String get couldNotUpdatePassword;

  /// No description provided for @discoverSriLanka.
  ///
  /// In en, this message translates to:
  /// **'DISCOVER SRI LANKA'**
  String get discoverSriLanka;

  /// No description provided for @ayubowan.
  ///
  /// In en, this message translates to:
  /// **'Ayubowan!'**
  String get ayubowan;

  /// No description provided for @ayubowanUser.
  ///
  /// In en, this message translates to:
  /// **'Ayubowan, {name}!'**
  String ayubowanUser(String name);

  /// No description provided for @whereToNext.
  ///
  /// In en, this message translates to:
  /// **'Where to next in Sri Lanka?'**
  String get whereToNext;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Beaches, kottu, waterfalls…'**
  String get searchHint;

  /// No description provided for @homeKicker.
  ///
  /// In en, this message translates to:
  /// **'{weekday} · Sri Lanka'**
  String homeKicker(String weekday);

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi {name} — where to, then?'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingGuest.
  ///
  /// In en, this message translates to:
  /// **'Where to, then?'**
  String get homeGreetingGuest;

  /// No description provided for @trendingThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Trending This Week'**
  String get trendingThisWeek;

  /// No description provided for @couldNotLoadPlaces.
  ///
  /// In en, this message translates to:
  /// **'Could not load places.'**
  String get couldNotLoadPlaces;

  /// No description provided for @pullToRefreshError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Pull to refresh.'**
  String get pullToRefreshError;

  /// No description provided for @noPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'No places found for \"{query}\"'**
  String noPlacesFound(String query);

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'COMMUNITY'**
  String get community;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @priceLevel.
  ///
  /// In en, this message translates to:
  /// **'Price level'**
  String get priceLevel;

  /// No description provided for @openNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get openNow;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @opensTime.
  ///
  /// In en, this message translates to:
  /// **'Opens {time}'**
  String opensTime(String time);

  /// No description provided for @closesTime.
  ///
  /// In en, this message translates to:
  /// **'Closes {time}'**
  String closesTime(String time);

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @travellerPhotos.
  ///
  /// In en, this message translates to:
  /// **'Traveller photos'**
  String get travellerPhotos;

  /// No description provided for @whatPeopleSaid.
  ///
  /// In en, this message translates to:
  /// **'What people said'**
  String get whatPeopleSaid;

  /// No description provided for @mostHelpful.
  ///
  /// In en, this message translates to:
  /// **'Most helpful'**
  String get mostHelpful;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get Directions'**
  String get getDirections;

  /// No description provided for @directionsOpenInMapTab.
  ///
  /// In en, this message translates to:
  /// **'Directions open in the Map tab.'**
  String get directionsOpenInMapTab;

  /// No description provided for @writeAReview.
  ///
  /// In en, this message translates to:
  /// **'Write a Review'**
  String get writeAReview;

  /// No description provided for @couldNotLoadThisPlace.
  ///
  /// In en, this message translates to:
  /// **'Could not load this place.'**
  String get couldNotLoadThisPlace;

  /// No description provided for @couldNotLoadReviews.
  ///
  /// In en, this message translates to:
  /// **'Could not load reviews.'**
  String get couldNotLoadReviews;

  /// No description provided for @noReviewsYetBeFirst.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet — be the first to share your visit!'**
  String get noReviewsYetBeFirst;

  /// No description provided for @nReviews.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String nReviews(String count);

  /// No description provided for @youRated.
  ///
  /// In en, this message translates to:
  /// **'You: {rating}★'**
  String youRated(String rating);

  /// No description provided for @viewPlace.
  ///
  /// In en, this message translates to:
  /// **'View Place'**
  String get viewPlace;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @chooseAPlace.
  ///
  /// In en, this message translates to:
  /// **'Choose a place'**
  String get chooseAPlace;

  /// No description provided for @chooseAPlaceToReview.
  ///
  /// In en, this message translates to:
  /// **'Choose a place to review.'**
  String get chooseAPlaceToReview;

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRating;

  /// No description provided for @tapStarsToRate.
  ///
  /// In en, this message translates to:
  /// **'Tap the stars to rate your visit.'**
  String get tapStarsToRate;

  /// No description provided for @yourReview.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get yourReview;

  /// No description provided for @shareWhatYouLoved.
  ///
  /// In en, this message translates to:
  /// **'Share what you loved — the food, the views, the welcome…'**
  String get shareWhatYouLoved;

  /// No description provided for @tellUsMore.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little more — at least 10 characters.'**
  String get tellUsMore;

  /// No description provided for @addPhotosOptional.
  ///
  /// In en, this message translates to:
  /// **'Add photos (optional, up to 3)'**
  String get addPhotosOptional;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @postReview.
  ///
  /// In en, this message translates to:
  /// **'Post Review'**
  String get postReview;

  /// No description provided for @reviewPostedThankYou.
  ///
  /// In en, this message translates to:
  /// **'Review posted. Thank you!'**
  String get reviewPostedThankYou;

  /// No description provided for @thisPlaceNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This place no longer exists.'**
  String get thisPlaceNoLongerExists;

  /// No description provided for @addAPlace.
  ///
  /// In en, this message translates to:
  /// **'Add a Place'**
  String get addAPlace;

  /// No description provided for @addPlace.
  ///
  /// In en, this message translates to:
  /// **'Add Place'**
  String get addPlace;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @pickACategory.
  ///
  /// In en, this message translates to:
  /// **'Pick a category.'**
  String get pickACategory;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @chooseADistrict.
  ///
  /// In en, this message translates to:
  /// **'Choose a district'**
  String get chooseADistrict;

  /// No description provided for @districtRequired.
  ///
  /// In en, this message translates to:
  /// **'District is required'**
  String get districtRequired;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @photoOptional.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get photoOptional;

  /// No description provided for @locationTapMap.
  ///
  /// In en, this message translates to:
  /// **'Location — tap the map or use your position'**
  String get locationTapMap;

  /// No description provided for @searchTownOrLandmark.
  ///
  /// In en, this message translates to:
  /// **'Search a town or landmark'**
  String get searchTownOrLandmark;

  /// No description provided for @searchExampleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ella, Galle Fort'**
  String get searchExampleHint;

  /// No description provided for @useMyCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyCurrentLocation;

  /// No description provided for @enableLocationToUse.
  ///
  /// In en, this message translates to:
  /// **'Enable location to use your position.'**
  String get enableLocationToUse;

  /// No description provided for @dropAPin.
  ///
  /// In en, this message translates to:
  /// **'Drop a pin for the location.'**
  String get dropAPin;

  /// No description provided for @openingHoursOptional.
  ///
  /// In en, this message translates to:
  /// **'Opening hours (optional)'**
  String get openingHoursOptional;

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at'**
  String get opensAt;

  /// No description provided for @closesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes at'**
  String get closesAt;

  /// No description provided for @couldNotAddPlace.
  ///
  /// In en, this message translates to:
  /// **'Could not add the place. Please try again.'**
  String get couldNotAddPlace;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @couldNotLoadLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load the leaderboard.'**
  String get couldNotLoadLeaderboard;

  /// No description provided for @nPts.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String nPts(String points);

  /// No description provided for @ptsToReach.
  ///
  /// In en, this message translates to:
  /// **'{points} pts to reach #{rank}'**
  String ptsToReach(String points, String rank);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @yourReviews.
  ///
  /// In en, this message translates to:
  /// **'Your Reviews'**
  String get yourReviews;

  /// No description provided for @yourFavorites.
  ///
  /// In en, this message translates to:
  /// **'Your Favorites'**
  String get yourFavorites;

  /// No description provided for @couldNotLoadYourReviews.
  ///
  /// In en, this message translates to:
  /// **'Could not load your reviews.'**
  String get couldNotLoadYourReviews;

  /// No description provided for @couldNotLoadYourFavorites.
  ///
  /// In en, this message translates to:
  /// **'Could not load your favorites.'**
  String get couldNotLoadYourFavorites;

  /// No description provided for @noReviewsYetVisit.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Visit a place and share your experience!'**
  String get noReviewsYetVisit;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon.'**
  String get comingSoon;

  /// No description provided for @couldNotLoadMap.
  ///
  /// In en, this message translates to:
  /// **'Could not load the map.'**
  String get couldNotLoadMap;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @categoryAllPlaces.
  ///
  /// In en, this message translates to:
  /// **'All Places'**
  String get categoryAllPlaces;

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get categoryNature;

  /// No description provided for @categoryBeaches.
  ///
  /// In en, this message translates to:
  /// **'Beaches'**
  String get categoryBeaches;

  /// No description provided for @categoryHotels.
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get categoryHotels;

  /// No description provided for @categoryTemples.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get categoryTemples;

  /// No description provided for @categoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// No description provided for @nPlaces.
  ///
  /// In en, this message translates to:
  /// **'{count} places'**
  String nPlaces(String count);

  /// No description provided for @categoryBlurbAll.
  ///
  /// In en, this message translates to:
  /// **'Every reviewed spot across the island, rated by travellers.'**
  String get categoryBlurbAll;

  /// No description provided for @categoryBlurbFood.
  ///
  /// In en, this message translates to:
  /// **'Rice and curry, kottu stalls and seaside seafood worth the detour.'**
  String get categoryBlurbFood;

  /// No description provided for @categoryBlurbNature.
  ///
  /// In en, this message translates to:
  /// **'Rainforests, waterfalls and hill-country trails.'**
  String get categoryBlurbNature;

  /// No description provided for @categoryBlurbBeaches.
  ///
  /// In en, this message translates to:
  /// **'Golden coastlines, surf breaks and quiet coves.'**
  String get categoryBlurbBeaches;

  /// No description provided for @categoryBlurbHotels.
  ///
  /// In en, this message translates to:
  /// **'Places to stay, from beach cabanas to hill-country bungalows.'**
  String get categoryBlurbHotels;

  /// No description provided for @categoryBlurbTemples.
  ///
  /// In en, this message translates to:
  /// **'Ancient stupas, cave temples and sacred sites.'**
  String get categoryBlurbTemples;

  /// No description provided for @categoryBlurbShopping.
  ///
  /// In en, this message translates to:
  /// **'Markets, boutiques and handicrafts to bring home.'**
  String get categoryBlurbShopping;

  /// No description provided for @placesYoullLove.
  ///
  /// In en, this message translates to:
  /// **'Places You\'ll Love'**
  String get placesYoullLove;

  /// No description provided for @exploreSriLanka.
  ///
  /// In en, this message translates to:
  /// **'Explore Sri Lanka'**
  String get exploreSriLanka;

  /// No description provided for @cantFindAddPlace.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Add this place'**
  String get cantFindAddPlace;

  /// No description provided for @locationAccessSortByDistance.
  ///
  /// In en, this message translates to:
  /// **'Enable location access to sort by distance.'**
  String get locationAccessSortByDistance;

  /// No description provided for @noResultsFoundForQuery.
  ///
  /// In en, this message translates to:
  /// **'No results found for \"{query}\".'**
  String noResultsFoundForQuery(String query);

  /// No description provided for @searchFailedCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Search failed — check your connection.'**
  String get searchFailedCheckConnection;

  /// No description provided for @leaderboardEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Be the first to post a review and claim #1!'**
  String get leaderboardEmptyState;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @noFavoritesYetTapHeart.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Tap the heart on a place you love!'**
  String get noFavoritesYetTapHeart;

  /// No description provided for @aPlace.
  ///
  /// In en, this message translates to:
  /// **'A place'**
  String get aPlace;

  /// No description provided for @reportReview.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportReview;

  /// No description provided for @reportThisReview.
  ///
  /// In en, this message translates to:
  /// **'Report this review'**
  String get reportThisReview;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonFake.
  ///
  /// In en, this message translates to:
  /// **'Fake or misleading'**
  String get reportReasonFake;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Additional details (optional)'**
  String get reportNoteOptional;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReport;

  /// No description provided for @reportSubmittedThankYou.
  ///
  /// In en, this message translates to:
  /// **'Report submitted. Thank you for helping keep reviews trustworthy.'**
  String get reportSubmittedThankYou;

  /// No description provided for @couldNotSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the report. Please try again.'**
  String get couldNotSubmitReport;

  /// No description provided for @deletePlace.
  ///
  /// In en, this message translates to:
  /// **'Delete place'**
  String get deletePlace;

  /// No description provided for @deletePlaceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this place?'**
  String get deletePlaceConfirmTitle;

  /// No description provided for @deletePlaceConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the place and all its reviews. This cannot be undone.'**
  String get deletePlaceConfirmBody;

  /// No description provided for @couldNotDeletePlace.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the place. Please try again.'**
  String get couldNotDeletePlace;

  /// No description provided for @moderation.
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get moderation;

  /// No description provided for @noOpenReports.
  ///
  /// In en, this message translates to:
  /// **'No open reports.'**
  String get noOpenReports;

  /// No description provided for @couldNotLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports.'**
  String get couldNotLoadReports;

  /// No description provided for @deleteReview.
  ///
  /// In en, this message translates to:
  /// **'Delete review'**
  String get deleteReview;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @reviewIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Review {id}'**
  String reviewIdLabel(String id);

  /// No description provided for @photoComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Photo coming soon'**
  String get photoComingSoon;

  /// No description provided for @photoBy.
  ///
  /// In en, this message translates to:
  /// **'Photo: {author}'**
  String photoBy(String author);

  /// No description provided for @photoCredits.
  ///
  /// In en, this message translates to:
  /// **'Photo credits'**
  String get photoCredits;

  /// No description provided for @photoCreditsIntro.
  ///
  /// In en, this message translates to:
  /// **'Place photos are used under their licences. Tap one for its source and licence.'**
  String get photoCreditsIntro;

  /// No description provided for @photoLicence.
  ///
  /// In en, this message translates to:
  /// **'Licence'**
  String get photoLicence;

  /// No description provided for @photoSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get photoSource;

  /// No description provided for @copyCredit.
  ///
  /// In en, this message translates to:
  /// **'Copy credit'**
  String get copyCredit;

  /// No description provided for @creditCopied.
  ///
  /// In en, this message translates to:
  /// **'Credit copied'**
  String get creditCopied;

  /// No description provided for @noPhotoCredits.
  ///
  /// In en, this message translates to:
  /// **'No credited photos yet.'**
  String get noPhotoCredits;

  /// No description provided for @homeKickerNear.
  ///
  /// In en, this message translates to:
  /// **'{weekday} · {district}'**
  String homeKickerNear(String weekday, String district);

  /// No description provided for @exploreByMood.
  ///
  /// In en, this message translates to:
  /// **'Explore by mood'**
  String get exploreByMood;

  /// No description provided for @topRatedOnTheIsland.
  ///
  /// In en, this message translates to:
  /// **'Top rated on the island'**
  String get topRatedOnTheIsland;

  /// No description provided for @nearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYou;

  /// No description provided for @nearYouLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'See what\'s near you'**
  String get nearYouLocationTitle;

  /// No description provided for @nearYouLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see real distances and the places closest to you.'**
  String get nearYouLocationBody;

  /// No description provided for @turnOnLocation.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get turnOnLocation;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @popularRightNow.
  ///
  /// In en, this message translates to:
  /// **'Popular right now'**
  String get popularRightNow;

  /// No description provided for @clearRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearRecentSearches;

  /// No description provided for @nMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String nMatches(int count);

  /// No description provided for @noPlacesMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No places match these filters.'**
  String get noPlacesMatchFilters;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFilters;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sortRating;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get sortNearest;

  /// No description provided for @showAllCategories.
  ///
  /// In en, this message translates to:
  /// **'Show all categories'**
  String get showAllCategories;

  /// No description provided for @oneReview.
  ///
  /// In en, this message translates to:
  /// **'1 review'**
  String get oneReview;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @reportSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what\'s wrong. A moderator reviews every report.'**
  String get reportSheetBody;

  /// No description provided for @photoNofM.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {count}'**
  String photoNofM(int index, int count);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @signInToSave.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save places.'**
  String get signInToSave;

  /// No description provided for @couldNotUpdateSaved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update Saved. Try again.'**
  String get couldNotUpdateSaved;

  /// No description provided for @savePlace.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get savePlace;

  /// No description provided for @removeFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from Saved'**
  String get removeFromSaved;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @couldNotOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open a maps app.'**
  String get couldNotOpenMaps;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @ratingWord1.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get ratingWord1;

  /// No description provided for @ratingWord2.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get ratingWord2;

  /// No description provided for @ratingWord3.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ratingWord3;

  /// No description provided for @ratingWord4.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get ratingWord4;

  /// No description provided for @ratingWord5.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get ratingWord5;

  /// No description provided for @nStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String nStars(int count);

  /// No description provided for @howWasIt.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get howWasIt;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @signInToAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add photos to your review.'**
  String get signInToAddPhotos;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @nMoreCharacters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more character to go} other{{count} more characters to go}}'**
  String nMoreCharacters(int count);

  /// No description provided for @readyToPost.
  ///
  /// In en, this message translates to:
  /// **'Ready to post.'**
  String get readyToPost;

  /// No description provided for @couldNotPostReview.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t post your review. Check your connection and try again.'**
  String get couldNotPostReview;

  /// No description provided for @alreadyReviewedPlace.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already reviewed this place.'**
  String get alreadyReviewedPlace;

  /// No description provided for @writeAnother.
  ///
  /// In en, this message translates to:
  /// **'Write another'**
  String get writeAnother;

  /// No description provided for @yourPointsAndRank.
  ///
  /// In en, this message translates to:
  /// **'You have {points} points and rank #{rank}.'**
  String yourPointsAndRank(int points, int rank);

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @yourRank.
  ///
  /// In en, this message translates to:
  /// **'Your rank'**
  String get yourRank;

  /// No description provided for @searchPlaces.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get searchPlaces;

  /// No description provided for @stepNofM.
  ///
  /// In en, this message translates to:
  /// **'Step {index} of {count}'**
  String stepNofM(int index, int count);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on any place to keep it here.'**
  String get savedEmptyBody;

  /// No description provided for @explorePlaces.
  ///
  /// In en, this message translates to:
  /// **'Explore places'**
  String get explorePlaces;

  /// No description provided for @couldNotLoadSaved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your saved places.'**
  String get couldNotLoadSaved;

  /// No description provided for @placeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String placeCount(int count);

  /// No description provided for @rank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get rank;

  /// No description provided for @explored.
  ///
  /// In en, this message translates to:
  /// **'Explored'**
  String get explored;

  /// No description provided for @categoriesExplored.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} categories'**
  String categoriesExplored(int count, int total);

  /// No description provided for @notYetExplored.
  ///
  /// In en, this message translates to:
  /// **'not yet explored'**
  String get notYetExplored;

  /// No description provided for @nReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String nReviewsCount(int count);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can sign back in any time with your email and password.'**
  String get signOutConfirmBody;

  /// No description provided for @topReviewers.
  ///
  /// In en, this message translates to:
  /// **'Top reviewers'**
  String get topReviewers;

  /// No description provided for @movedUp.
  ///
  /// In en, this message translates to:
  /// **'Up {count} since yesterday'**
  String movedUp(int count);

  /// No description provided for @movedDown.
  ///
  /// In en, this message translates to:
  /// **'Down {count} since yesterday'**
  String movedDown(int count);

  /// No description provided for @rankNumber.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}'**
  String rankNumber(int rank);

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @resetPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you signed up with and we\'ll send you a reset link.'**
  String get resetPasswordBody;

  /// No description provided for @setNewPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password with at least 6 characters.'**
  String get setNewPasswordBody;

  /// No description provided for @mapIsland.
  ///
  /// In en, this message translates to:
  /// **'Island'**
  String get mapIsland;

  /// No description provided for @mapStreets.
  ///
  /// In en, this message translates to:
  /// **'Streets'**
  String get mapStreets;

  /// No description provided for @showWholeIsland.
  ///
  /// In en, this message translates to:
  /// **'Show the whole island'**
  String get showWholeIsland;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @noPlacesInCategory.
  ///
  /// In en, this message translates to:
  /// **'No places here yet.'**
  String get noPlacesInCategory;

  /// No description provided for @placeBasics.
  ///
  /// In en, this message translates to:
  /// **'The basics'**
  String get placeBasics;

  /// No description provided for @moderationEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Reports from the community will appear here.'**
  String get moderationEmptyBody;

  /// No description provided for @deleteReviewConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this review?'**
  String get deleteReviewConfirmTitle;

  /// No description provided for @deleteReviewConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The review and its photos are removed for everyone. This can\'t be undone.'**
  String get deleteReviewConfirmBody;

  /// No description provided for @couldNotResolveReport.
  ///
  /// In en, this message translates to:
  /// **'Could not update the report. Please try again.'**
  String get couldNotResolveReport;

  /// No description provided for @reportedReview.
  ///
  /// In en, this message translates to:
  /// **'Reported review'**
  String get reportedReview;

  /// No description provided for @reviewNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This review is no longer available.'**
  String get reviewNoLongerAvailable;

  /// No description provided for @nOpenReports.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open report} other{{count} open reports}}'**
  String nOpenReports(int count);

  /// No description provided for @newPlace.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newPlace;

  /// No description provided for @notYetRated.
  ///
  /// In en, this message translates to:
  /// **'Not yet rated'**
  String get notYetRated;

  /// No description provided for @notYetRatedBody.
  ///
  /// In en, this message translates to:
  /// **'Nobody has reviewed this place yet. Yours would be the first rating.'**
  String get notYetRatedBody;

  /// No description provided for @notOnLeaderboardYet.
  ///
  /// In en, this message translates to:
  /// **'You\'re not on the board yet. Post a review to earn your first points.'**
  String get notOnLeaderboardYet;

  /// No description provided for @listedBy.
  ///
  /// In en, this message translates to:
  /// **'Listed by'**
  String get listedBy;

  /// No description provided for @aFellowTraveller.
  ///
  /// In en, this message translates to:
  /// **'A fellow traveller'**
  String get aFellowTraveller;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
