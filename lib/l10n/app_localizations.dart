import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('ms')
  ];

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick date and time'**
  String get pickDateTime;

  /// No description provided for @errCustomExpiryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose the date and time for the custom expiry.'**
  String get errCustomExpiryRequired;

  /// No description provided for @errCustomExpiryPast.
  ///
  /// In en, this message translates to:
  /// **'The expiry time must be at least 10 minutes from now.'**
  String get errCustomExpiryPast;

  /// No description provided for @shareFood.
  ///
  /// In en, this message translates to:
  /// **'Share Food'**
  String get shareFood;

  /// No description provided for @editPost.
  ///
  /// In en, this message translates to:
  /// **'Edit Post'**
  String get editPost;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addPhoto;

  /// No description provided for @labelCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get labelCategory;

  /// No description provided for @labelPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (RM)'**
  String get labelPrice;

  /// No description provided for @priceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3.50'**
  String get priceHint;

  /// No description provided for @labelTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get labelTitle;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Leftover pizza from event'**
  String get titleHint;

  /// No description provided for @labelLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get labelLocation;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Near Dewan Kuliah, Block A'**
  String get locationHint;

  /// No description provided for @pickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup location'**
  String get pickupLocation;

  /// No description provided for @locationOther.
  ///
  /// In en, this message translates to:
  /// **'Other (type it below)'**
  String get locationOther;

  /// No description provided for @locationNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Extra details (optional), e.g. beside the notice board'**
  String get locationNoteHint;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyLocation;

  /// No description provided for @locationPinned.
  ///
  /// In en, this message translates to:
  /// **'Location pinned (tap to update)'**
  String get locationPinned;

  /// No description provided for @gpsPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only use this if you are at the pickup spot. Others will see this pin.'**
  String get gpsPrivacyNote;

  /// No description provided for @errLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Please turn on location (GPS) on your phone.'**
  String get errLocationOff;

  /// No description provided for @errLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied. You can type the place instead.'**
  String get errLocationDenied;

  /// No description provided for @errLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location. Please try again or type the place.'**
  String get errLocationFailed;

  /// No description provided for @labelExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expires in'**
  String get labelExpiry;

  /// No description provided for @opt2Hours.
  ///
  /// In en, this message translates to:
  /// **'2 hours'**
  String get opt2Hours;

  /// No description provided for @opt4Hours.
  ///
  /// In en, this message translates to:
  /// **'4 hours'**
  String get opt4Hours;

  /// No description provided for @optEndOfToday.
  ///
  /// In en, this message translates to:
  /// **'End of today'**
  String get optEndOfToday;

  /// No description provided for @optCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get optCustom;

  /// No description provided for @postButton.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postButton;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @labelStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get labelStatus;

  /// No description provided for @errTitleLocation.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the title and location.'**
  String get errTitleLocation;

  /// No description provided for @errPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a price greater than 0 for discount food.'**
  String get errPriceRequired;

  /// No description provided for @errImageUpload.
  ///
  /// In en, this message translates to:
  /// **'Image upload failed. Try again.'**
  String get errImageUpload;

  /// No description provided for @menuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuEdit;

  /// No description provided for @menuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get menuDelete;

  /// No description provided for @menuReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get menuReport;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this post?'**
  String get reportTitle;

  /// No description provided for @reasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or fake post'**
  String get reasonSpam;

  /// No description provided for @reasonWrongInfo.
  ///
  /// In en, this message translates to:
  /// **'Wrong information'**
  String get reasonWrongInfo;

  /// No description provided for @reasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reasonInappropriate;

  /// No description provided for @reasonFinished.
  ///
  /// In en, this message translates to:
  /// **'Food already finished'**
  String get reasonFinished;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your report was sent to the admin.'**
  String get reportThanks;

  /// No description provided for @errReportOwn.
  ///
  /// In en, this message translates to:
  /// **'You can\'t report your own post.'**
  String get errReportOwn;

  /// No description provided for @errAlreadyReported.
  ///
  /// In en, this message translates to:
  /// **'You already reported this post.'**
  String get errAlreadyReported;

  /// No description provided for @errReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Please try again.'**
  String get errReportFailed;

  /// No description provided for @errLoginFirst.
  ///
  /// In en, this message translates to:
  /// **'Please log in first.'**
  String get errLoginFirst;

  /// No description provided for @expiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires: {time}'**
  String expiresAt(String time);

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get unknownUser;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @myPosts.
  ///
  /// In en, this message translates to:
  /// **'My Posts'**
  String get myPosts;

  /// No description provided for @noPostsYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t posted anything yet.'**
  String get noPostsYet;

  /// No description provided for @viewPublicProfile.
  ///
  /// In en, this message translates to:
  /// **'View my public profile'**
  String get viewPublicProfile;

  /// No description provided for @rateUser.
  ///
  /// In en, this message translates to:
  /// **'Rate this user'**
  String get rateUser;

  /// No description provided for @editMyRating.
  ///
  /// In en, this message translates to:
  /// **'Edit my rating'**
  String get editMyRating;

  /// No description provided for @ratingSummary.
  ///
  /// In en, this message translates to:
  /// **'{average} out of 5  •  {count} rating(s)'**
  String ratingSummary(String average, int count);

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews ({count})'**
  String reviewsTitle(int count);

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get noReviewsYet;

  /// No description provided for @activePostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Active posts ({count})'**
  String activePostsTitle(int count);

  /// No description provided for @noActivePosts.
  ///
  /// In en, this message translates to:
  /// **'No active posts right now.'**
  String get noActivePosts;

  /// No description provided for @profileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This profile isn\'t available.'**
  String get profileUnavailable;

  /// No description provided for @rateSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps others trust people who share food.'**
  String get rateSheetSubtitle;

  /// No description provided for @tapStarFirst.
  ///
  /// In en, this message translates to:
  /// **'Please tap a star first.'**
  String get tapStarFirst;

  /// No description provided for @commentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment (optional)'**
  String get commentHint;

  /// No description provided for @saveRating.
  ///
  /// In en, this message translates to:
  /// **'Save rating'**
  String get saveRating;

  /// No description provided for @removeMyRating.
  ///
  /// In en, this message translates to:
  /// **'Remove my rating'**
  String get removeMyRating;

  /// No description provided for @ratingSaved.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your rating was saved.'**
  String get ratingSaved;

  /// No description provided for @ratingRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your rating was removed.'**
  String get ratingRemoved;

  /// No description provided for @errRatingSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t rate yourself.'**
  String get errRatingSelf;

  /// No description provided for @errChooseStars.
  ///
  /// In en, this message translates to:
  /// **'Please choose 1 to 5 stars.'**
  String get errChooseStars;

  /// No description provided for @errRatingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your rating. Please try again.'**
  String get errRatingFailed;

  /// No description provided for @errRatingRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove your rating. Please try again.'**
  String get errRatingRemoveFailed;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hi 👋'**
  String get greeting;

  /// No description provided for @greetingNamed.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name} 👋'**
  String greetingNamed(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s available today?'**
  String get homeSubtitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search food or location'**
  String get searchHint;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'All >'**
  String get seeAll;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @catFree.
  ///
  /// In en, this message translates to:
  /// **'Free Food'**
  String get catFree;

  /// No description provided for @catDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount Food'**
  String get catDiscount;

  /// No description provided for @statusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statusAvailable;

  /// No description provided for @statusLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get statusLimited;

  /// No description provided for @statusFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get statusFinished;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @expiresInDays.
  ///
  /// In en, this message translates to:
  /// **'Expires in {days}d'**
  String expiresInDays(int days);

  /// No description provided for @expiresInHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'Expires in {hours}h {minutes}m'**
  String expiresInHoursMinutes(int hours, int minutes);

  /// No description provided for @expiresInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Expires in {minutes}m'**
  String expiresInMinutes(int minutes);

  /// No description provided for @noFoodYet.
  ///
  /// In en, this message translates to:
  /// **'No food posted yet.\nBe the first to share!'**
  String get noFoodYet;

  /// No description provided for @noCategoryNow.
  ///
  /// In en, this message translates to:
  /// **'No {category} right now.\nCheck back soon!'**
  String noCategoryNow(String category);

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\".'**
  String noResultsFor(String query);

  /// No description provided for @noCategorySection.
  ///
  /// In en, this message translates to:
  /// **'No {category} right now.'**
  String noCategorySection(String category);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to'**
  String get verifyEmailSentTo;

  /// No description provided for @verifyEmailInstructions.
  ///
  /// In en, this message translates to:
  /// **'Open the link, then come back here and tap the button below. Check your Spam folder if you cannot find it.'**
  String get verifyEmailInstructions;

  /// No description provided for @iVerified.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified my email'**
  String get iVerified;

  /// No description provided for @resendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get resendEmail;

  /// No description provided for @resendEmailIn.
  ///
  /// In en, this message translates to:
  /// **'Resend email ({seconds}s)'**
  String resendEmailIn(int seconds);

  /// No description provided for @notVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet. Open the link in the email, then try again.'**
  String get notVerifiedYet;

  /// No description provided for @verificationEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Email sent. Check your inbox and your Spam folder.'**
  String get verificationEmailSent;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @errUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get errUsernameTaken;

  /// No description provided for @errRegisterFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account. Please try another username.'**
  String get errRegisterFailed;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get errEmailInUse;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get errInvalidEmail;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password should be at least 6 characters.'**
  String get errWeakPassword;

  /// No description provided for @errInvalidLogin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errInvalidLogin;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check and try again.'**
  String get errNetwork;

  /// No description provided for @errTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errTooManyRequests;

  /// No description provided for @errSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the email. Please try again.'**
  String get errSendFailed;

  /// No description provided for @errAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get errAuthFailed;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errUnknown;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'FoodShare'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Reduce waste, share meals'**
  String get tagline;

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
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown on your profile. Letters, numbers, _'**
  String get usernameHelper;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @phoneHelper.
  ///
  /// In en, this message translates to:
  /// **'Private. Not shown to other users.'**
  String get phoneHelper;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @noAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get noAccountRegister;

  /// No description provided for @haveAccountLogIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log In'**
  String get haveAccountLogIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @joinCommunity.
  ///
  /// In en, this message translates to:
  /// **'Join the FoodShare community'**
  String get joinCommunity;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @bahasaMalaysia.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Malaysia'**
  String get bahasaMalaysia;

  /// No description provided for @enterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter your email first, then tap \'Forgot Password\'.'**
  String get enterEmailFirst;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent to {email}'**
  String resetLinkSent(String email);

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all the fields.'**
  String get fillAllFields;

  /// No description provided for @usernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Username must be 3-20 characters: letters, numbers or _ only.'**
  String get usernameInvalid;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number, for example 0123456789.'**
  String get phoneInvalid;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get passwordsDontMatch;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created! We sent a verification link to {email}. Verify it (check Spam too), then log in.'**
  String registerSuccess(String email);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ms': return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
