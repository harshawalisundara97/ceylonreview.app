// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ceylon Review';

  @override
  String get tagline => 'Places you\'ll love, across the island';

  @override
  String get navHome => 'Home';

  @override
  String get navMap => 'Map';

  @override
  String get navRanks => 'Ranks';

  @override
  String get navPost => 'Post';

  @override
  String get navFeed => 'Feed';

  @override
  String get navProfile => 'You';

  @override
  String get navSaved => 'Saved';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get passwordMin6 => 'Password must be at least 6 characters';

  @override
  String get explore => 'Explore';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyHaveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get newHereCreateAccount => 'New here? Create an account';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get accountCreatedCheckEmail =>
      'Account created! Check your email to confirm, then sign in.';

  @override
  String get genericConnectionError =>
      'Something went wrong. Check your connection and try again.';

  @override
  String get resetYourPassword => 'Reset your password';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get cancel => 'Cancel';

  @override
  String get checkYourEmail => 'Check your email';

  @override
  String resetLinkSent(String email) {
    return 'If an account exists for $email, a reset link is on its way.';
  }

  @override
  String get done => 'Done';

  @override
  String get setNewPassword => 'Set a new password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match';

  @override
  String get updatePassword => 'Update password';

  @override
  String get couldNotUpdatePassword =>
      'Could not update your password. Try again.';

  @override
  String get discoverSriLanka => 'DISCOVER SRI LANKA';

  @override
  String get ayubowan => 'Ayubowan!';

  @override
  String ayubowanUser(String name) {
    return 'Ayubowan, $name!';
  }

  @override
  String get whereToNext => 'Where to next in Sri Lanka?';

  @override
  String get searchHint => 'Beaches, kottu, waterfalls…';

  @override
  String homeKicker(String weekday) {
    return '$weekday · Sri Lanka';
  }

  @override
  String homeGreeting(String name) {
    return 'Hi $name — where to, then?';
  }

  @override
  String get homeGreetingGuest => 'Where to, then?';

  @override
  String get trendingThisWeek => 'Trending This Week';

  @override
  String get couldNotLoadPlaces => 'Could not load places.';

  @override
  String get pullToRefreshError => 'Something went wrong. Pull to refresh.';

  @override
  String noPlacesFound(String query) {
    return 'No places found for \"$query\"';
  }

  @override
  String get community => 'COMMUNITY';

  @override
  String get filters => 'Filters';

  @override
  String get sortBy => 'Sort by';

  @override
  String get price => 'Price';

  @override
  String get priceLevel => 'Price level';

  @override
  String get openNow => 'Open now';

  @override
  String get closed => 'Closed';

  @override
  String opensTime(String time) {
    return 'Opens $time';
  }

  @override
  String closesTime(String time) {
    return 'Closes $time';
  }

  @override
  String get reset => 'Reset';

  @override
  String get apply => 'Apply';

  @override
  String get reviews => 'Reviews';

  @override
  String get photos => 'Photos';

  @override
  String get travellerPhotos => 'Traveller photos';

  @override
  String get whatPeopleSaid => 'What people said';

  @override
  String get mostHelpful => 'Most helpful';

  @override
  String get share => 'Share';

  @override
  String get hours => 'Hours';

  @override
  String get getDirections => 'Get Directions';

  @override
  String get directionsOpenInMapTab => 'Directions open in the Map tab.';

  @override
  String get writeAReview => 'Write a Review';

  @override
  String get couldNotLoadThisPlace => 'Could not load this place.';

  @override
  String get couldNotLoadReviews => 'Could not load reviews.';

  @override
  String get noReviewsYetBeFirst =>
      'No reviews yet — be the first to share your visit!';

  @override
  String nReviews(String count) {
    return '$count reviews';
  }

  @override
  String youRated(String rating) {
    return 'You: $rating★';
  }

  @override
  String get viewPlace => 'View Place';

  @override
  String get place => 'Place';

  @override
  String get chooseAPlace => 'Choose a place';

  @override
  String get chooseAPlaceToReview => 'Choose a place to review.';

  @override
  String get yourRating => 'Your rating';

  @override
  String get tapStarsToRate => 'Tap the stars to rate your visit.';

  @override
  String get yourReview => 'Your review';

  @override
  String get shareWhatYouLoved =>
      'Share what you loved — the food, the views, the welcome…';

  @override
  String get tellUsMore => 'Tell us a little more — at least 10 characters.';

  @override
  String get addPhotosOptional => 'Add photos (optional, up to 3)';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get postReview => 'Post Review';

  @override
  String get reviewPostedThankYou => 'Review posted. Thank you!';

  @override
  String get thisPlaceNoLongerExists => 'This place no longer exists.';

  @override
  String get addAPlace => 'Add a Place';

  @override
  String get addPlace => 'Add Place';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get category => 'Category';

  @override
  String get pickACategory => 'Pick a category.';

  @override
  String get district => 'District';

  @override
  String get chooseADistrict => 'Choose a district';

  @override
  String get districtRequired => 'District is required';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get photoOptional => 'Photo (optional)';

  @override
  String get locationTapMap => 'Location — tap the map or use your position';

  @override
  String get searchTownOrLandmark => 'Search a town or landmark';

  @override
  String get searchExampleHint => 'e.g. Ella, Galle Fort';

  @override
  String get useMyCurrentLocation => 'Use my current location';

  @override
  String get enableLocationToUse => 'Enable location to use your position.';

  @override
  String get dropAPin => 'Drop a pin for the location.';

  @override
  String get openingHoursOptional => 'Opening hours (optional)';

  @override
  String get opensAt => 'Opens at';

  @override
  String get closesAt => 'Closes at';

  @override
  String get couldNotAddPlace => 'Could not add the place. Please try again.';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get couldNotLoadLeaderboard => 'Could not load the leaderboard.';

  @override
  String nPts(String points) {
    return '$points pts';
  }

  @override
  String ptsToReach(String points, String rank) {
    return '$points pts to reach #$rank';
  }

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get yourReviews => 'Your Reviews';

  @override
  String get yourFavorites => 'Your Favorites';

  @override
  String get couldNotLoadYourReviews => 'Could not load your reviews.';

  @override
  String get couldNotLoadYourFavorites => 'Could not load your favorites.';

  @override
  String get noReviewsYetVisit =>
      'No reviews yet. Visit a place and share your experience!';

  @override
  String get signOut => 'Sign Out';

  @override
  String get map => 'Map';

  @override
  String get search => 'Search';

  @override
  String get comingSoon => 'Coming soon.';

  @override
  String get couldNotLoadMap => 'Could not load the map.';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryAllPlaces => 'All Places';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryNature => 'Nature';

  @override
  String get categoryBeaches => 'Beaches';

  @override
  String get categoryHotels => 'Hotels';

  @override
  String get categoryTemples => 'Temples';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String nPlaces(String count) {
    return '$count places';
  }

  @override
  String get categoryBlurbAll =>
      'Every reviewed spot across the island, rated by travellers.';

  @override
  String get categoryBlurbFood =>
      'Rice and curry, kottu stalls and seaside seafood worth the detour.';

  @override
  String get categoryBlurbNature =>
      'Rainforests, waterfalls and hill-country trails.';

  @override
  String get categoryBlurbBeaches =>
      'Golden coastlines, surf breaks and quiet coves.';

  @override
  String get categoryBlurbHotels =>
      'Places to stay, from beach cabanas to hill-country bungalows.';

  @override
  String get categoryBlurbTemples =>
      'Ancient stupas, cave temples and sacred sites.';

  @override
  String get categoryBlurbShopping =>
      'Markets, boutiques and handicrafts to bring home.';

  @override
  String get placesYoullLove => 'Places You\'ll Love';

  @override
  String get exploreSriLanka => 'Explore Sri Lanka';

  @override
  String get cantFindAddPlace => 'Can\'t find it? Add this place';

  @override
  String get locationAccessSortByDistance =>
      'Enable location access to sort by distance.';

  @override
  String noResultsFoundForQuery(String query) {
    return 'No results found for \"$query\".';
  }

  @override
  String get searchFailedCheckConnection =>
      'Search failed — check your connection.';

  @override
  String get leaderboardEmptyState =>
      'Be the first to post a review and claim #1!';

  @override
  String get you => 'You';

  @override
  String get noFavoritesYetTapHeart =>
      'No favorites yet. Tap the heart on a place you love!';

  @override
  String get aPlace => 'A place';

  @override
  String get reportReview => 'Report';

  @override
  String get reportThisReview => 'Report this review';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonInappropriate => 'Inappropriate';

  @override
  String get reportReasonFake => 'Fake or misleading';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportNoteOptional => 'Additional details (optional)';

  @override
  String get submitReport => 'Submit report';

  @override
  String get reportSubmittedThankYou =>
      'Report submitted. Thank you for helping keep reviews trustworthy.';

  @override
  String get couldNotSubmitReport =>
      'Could not submit the report. Please try again.';

  @override
  String get deletePlace => 'Delete place';

  @override
  String get deletePlaceConfirmTitle => 'Delete this place?';

  @override
  String get deletePlaceConfirmBody =>
      'This permanently removes the place and all its reviews. This cannot be undone.';

  @override
  String get couldNotDeletePlace =>
      'Could not delete the place. Please try again.';

  @override
  String get moderation => 'Moderation';

  @override
  String get noOpenReports => 'No open reports.';

  @override
  String get couldNotLoadReports => 'Could not load reports.';

  @override
  String get deleteReview => 'Delete review';

  @override
  String get dismiss => 'Dismiss';

  @override
  String reviewIdLabel(String id) {
    return 'Review $id';
  }

  @override
  String get photoComingSoon => 'Photo coming soon';

  @override
  String photoBy(String author) {
    return 'Photo: $author';
  }

  @override
  String get photoCredits => 'Photo credits';

  @override
  String get photoCreditsIntro =>
      'Place photos are used under their licences. Tap one for its source and licence.';

  @override
  String get photoLicence => 'Licence';

  @override
  String get photoSource => 'Source';

  @override
  String get copyCredit => 'Copy credit';

  @override
  String get creditCopied => 'Credit copied';

  @override
  String get noPhotoCredits => 'No credited photos yet.';

  @override
  String homeKickerNear(String weekday, String district) {
    return '$weekday · $district';
  }

  @override
  String get exploreByMood => 'Explore by mood';

  @override
  String get topRatedOnTheIsland => 'Top rated on the island';

  @override
  String get nearYou => 'Near you';

  @override
  String get nearYouLocationTitle => 'See what\'s near you';

  @override
  String get nearYouLocationBody =>
      'Turn on location to see real distances and the places closest to you.';

  @override
  String get turnOnLocation => 'Turn on location';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get popularRightNow => 'Popular right now';

  @override
  String get clearRecentSearches => 'Clear';

  @override
  String nMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String get noPlacesMatchFilters => 'No places match these filters.';

  @override
  String get resetFilters => 'Reset filters';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortNearest => 'Nearest';

  @override
  String get showAllCategories => 'Show all categories';

  @override
  String get oneReview => '1 review';

  @override
  String get readMore => 'Read more';

  @override
  String get showLess => 'Show less';

  @override
  String get reportSheetBody =>
      'Tell us what\'s wrong. A moderator reviews every report.';

  @override
  String photoNofM(int index, int count) {
    return 'Photo $index of $count';
  }

  @override
  String get close => 'Close';

  @override
  String get tryAgain => 'Try again';

  @override
  String get goBack => 'Go back';

  @override
  String get signInToSave => 'Sign in to save places.';

  @override
  String get couldNotUpdateSaved => 'Couldn\'t update Saved. Try again.';

  @override
  String get savePlace => 'Save place';

  @override
  String get removeFromSaved => 'Remove from Saved';

  @override
  String get about => 'About';

  @override
  String get details => 'Details';

  @override
  String get location => 'Location';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get couldNotOpenMaps => 'Couldn\'t open a maps app.';

  @override
  String get directions => 'Directions';

  @override
  String get ratingWord1 => 'Poor';

  @override
  String get ratingWord2 => 'Fair';

  @override
  String get ratingWord3 => 'Good';

  @override
  String get ratingWord4 => 'Very good';

  @override
  String get ratingWord5 => 'Excellent';

  @override
  String nStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get howWasIt => 'How was it?';

  @override
  String get change => 'Change';

  @override
  String get addPhotos => 'Add photos';

  @override
  String get signInToAddPhotos => 'Sign in to add photos to your review.';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String nMoreCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more characters to go',
      one: '1 more character to go',
    );
    return '$_temp0';
  }

  @override
  String get readyToPost => 'Ready to post.';

  @override
  String get couldNotPostReview =>
      'Couldn\'t post your review. Check your connection and try again.';

  @override
  String get alreadyReviewedPlace => 'You\'ve already reviewed this place.';

  @override
  String get writeAnother => 'Write another';

  @override
  String yourPointsAndRank(int points, int rank) {
    return 'You have $points points and rank #$rank.';
  }

  @override
  String get points => 'Points';

  @override
  String get yourRank => 'Your rank';

  @override
  String get searchPlaces => 'Search places';

  @override
  String stepNofM(int index, int count) {
    return 'Step $index of $count';
  }

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get savedEmptyTitle => 'Nothing saved yet';

  @override
  String get savedEmptyBody => 'Tap the bookmark on any place to keep it here.';

  @override
  String get explorePlaces => 'Explore places';

  @override
  String get couldNotLoadSaved => 'Couldn\'t load your saved places.';

  @override
  String placeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get rank => 'Rank';

  @override
  String get explored => 'Explored';

  @override
  String categoriesExplored(int count, int total) {
    return '$count of $total categories';
  }

  @override
  String get notYetExplored => 'not yet explored';

  @override
  String nReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'Settings';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody =>
      'You can sign back in any time with your email and password.';

  @override
  String get topReviewers => 'Top reviewers';

  @override
  String movedUp(int count) {
    return 'Up $count since yesterday';
  }

  @override
  String movedDown(int count) {
    return 'Down $count since yesterday';
  }

  @override
  String rankNumber(int rank) {
    return 'Rank $rank';
  }

  @override
  String get signIn => 'Sign in';

  @override
  String get register => 'Register';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get resetPasswordBody =>
      'Enter the email you signed up with and we\'ll send you a reset link.';

  @override
  String get setNewPasswordBody =>
      'Choose a new password with at least 6 characters.';

  @override
  String get mapIsland => 'Island';

  @override
  String get mapStreets => 'Streets';

  @override
  String get showWholeIsland => 'Show the whole island';

  @override
  String get myLocation => 'My location';

  @override
  String get noPlacesInCategory => 'No places here yet.';

  @override
  String get placeBasics => 'The basics';

  @override
  String get moderationEmptyBody =>
      'Reports from the community will appear here.';

  @override
  String get deleteReviewConfirmTitle => 'Delete this review?';

  @override
  String get deleteReviewConfirmBody =>
      'The review and its photos are removed for everyone. This can\'t be undone.';

  @override
  String get couldNotResolveReport =>
      'Could not update the report. Please try again.';

  @override
  String get reportedReview => 'Reported review';

  @override
  String get reviewNoLongerAvailable => 'This review is no longer available.';

  @override
  String nOpenReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open reports',
      one: '1 open report',
    );
    return '$_temp0';
  }

  @override
  String get newPlace => 'New';

  @override
  String get notYetRated => 'Not yet rated';

  @override
  String get notYetRatedBody =>
      'Nobody has reviewed this place yet. Yours would be the first rating.';

  @override
  String get notOnLeaderboardYet =>
      'You\'re not on the board yet. Post a review to earn your first points.';

  @override
  String get listedBy => 'Listed by';

  @override
  String get aFellowTraveller => 'A fellow traveller';
}
