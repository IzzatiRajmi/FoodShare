// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get pickDateTime => 'Pick date and time';

  @override
  String get errCustomExpiryRequired => 'Please choose the date and time for the custom expiry.';

  @override
  String get errCustomExpiryPast => 'The expiry time must be at least 10 minutes from now.';

  @override
  String get shareFood => 'Share Food';

  @override
  String get editPost => 'Edit Post';

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get labelCategory => 'Category';

  @override
  String get labelPrice => 'Price (RM)';

  @override
  String get priceHint => 'e.g. 3.50';

  @override
  String get labelTitle => 'Title';

  @override
  String get titleHint => 'e.g. Leftover pizza from event';

  @override
  String get labelLocation => 'Location';

  @override
  String get locationHint => 'e.g. Near Dewan Kuliah, Block A';

  @override
  String get pickupLocation => 'Pickup location';

  @override
  String get locationOther => 'Other (type it below)';

  @override
  String get locationNoteHint => 'Extra details (optional), e.g. beside the notice board';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get locationPinned => 'Location pinned (tap to update)';

  @override
  String get gpsPrivacyNote => 'Only use this if you are at the pickup spot. Others will see this pin.';

  @override
  String get errLocationOff => 'Please turn on location (GPS) on your phone.';

  @override
  String get errLocationDenied => 'Location permission was denied. You can type the place instead.';

  @override
  String get errLocationFailed => 'Could not get your location. Please try again or type the place.';

  @override
  String get labelExpiry => 'Expires in';

  @override
  String get opt2Hours => '2 hours';

  @override
  String get opt4Hours => '4 hours';

  @override
  String get optEndOfToday => 'End of today';

  @override
  String get optCustom => 'Custom';

  @override
  String get postButton => 'Post';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get labelStatus => 'Status';

  @override
  String get errTitleLocation => 'Please fill in the title and location.';

  @override
  String get errPriceRequired => 'Please enter a price greater than 0 for discount food.';

  @override
  String get errImageUpload => 'Image upload failed. Try again.';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuDelete => 'Delete';

  @override
  String get menuReport => 'Report';

  @override
  String get reportTitle => 'Why are you reporting this post?';

  @override
  String get reasonSpam => 'Spam or fake post';

  @override
  String get reasonWrongInfo => 'Wrong information';

  @override
  String get reasonInappropriate => 'Inappropriate content';

  @override
  String get reasonFinished => 'Food already finished';

  @override
  String get reportThanks => 'Thanks, your report was sent to the admin.';

  @override
  String get errReportOwn => 'You can\'t report your own post.';

  @override
  String get errAlreadyReported => 'You already reported this post.';

  @override
  String get errReportFailed => 'Could not send the report. Please try again.';

  @override
  String get errLoginFirst => 'Please log in first.';

  @override
  String expiresAt(String time) {
    return 'Expires: $time';
  }

  @override
  String get unknownUser => 'Unknown user';

  @override
  String get noRatingsYet => 'No ratings yet';

  @override
  String get profileTitle => 'Profile';

  @override
  String get myProfile => 'My Profile';

  @override
  String get myPosts => 'My Posts';

  @override
  String get noPostsYet => 'You haven\'t posted anything yet.';

  @override
  String get viewPublicProfile => 'View my public profile';

  @override
  String get rateUser => 'Rate this user';

  @override
  String get editMyRating => 'Edit my rating';

  @override
  String ratingSummary(String average, int count) {
    return '$average out of 5  •  $count rating(s)';
  }

  @override
  String reviewsTitle(int count) {
    return 'Reviews ($count)';
  }

  @override
  String get noReviewsYet => 'No reviews yet.';

  @override
  String activePostsTitle(int count) {
    return 'Active posts ($count)';
  }

  @override
  String get noActivePosts => 'No active posts right now.';

  @override
  String get profileUnavailable => 'This profile isn\'t available.';

  @override
  String get rateSheetSubtitle => 'Your rating helps others trust people who share food.';

  @override
  String get tapStarFirst => 'Please tap a star first.';

  @override
  String get commentHint => 'Add a comment (optional)';

  @override
  String get saveRating => 'Save rating';

  @override
  String get removeMyRating => 'Remove my rating';

  @override
  String get ratingSaved => 'Thanks! Your rating was saved.';

  @override
  String get ratingRemoved => 'Your rating was removed.';

  @override
  String get errRatingSelf => 'You can\'t rate yourself.';

  @override
  String get errChooseStars => 'Please choose 1 to 5 stars.';

  @override
  String get errRatingFailed => 'Could not save your rating. Please try again.';

  @override
  String get errRatingRemoveFailed => 'Could not remove your rating. Please try again.';

  @override
  String get navHome => 'Home';

  @override
  String get navAdd => 'Add';

  @override
  String get navProfile => 'Profile';

  @override
  String get greeting => 'Hi 👋';

  @override
  String greetingNamed(String name) {
    return 'Hi, $name 👋';
  }

  @override
  String get homeSubtitle => 'What\'s available today?';

  @override
  String get searchHint => 'Search food or location';

  @override
  String get seeAll => 'All >';

  @override
  String get filterAll => 'All';

  @override
  String get catFree => 'Free Food';

  @override
  String get catDiscount => 'Discount Food';

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusLimited => 'Limited';

  @override
  String get statusFinished => 'Finished';

  @override
  String get free => 'Free';

  @override
  String get discount => 'Discount';

  @override
  String get expired => 'Expired';

  @override
  String expiresInDays(int days) {
    return 'Expires in ${days}d';
  }

  @override
  String expiresInHoursMinutes(int hours, int minutes) {
    return 'Expires in ${hours}h ${minutes}m';
  }

  @override
  String expiresInMinutes(int minutes) {
    return 'Expires in ${minutes}m';
  }

  @override
  String get noFoodYet => 'No food posted yet.\nBe the first to share!';

  @override
  String noCategoryNow(String category) {
    return 'No $category right now.\nCheck back soon!';
  }

  @override
  String noResultsFor(String query) {
    return 'No results for \"$query\".';
  }

  @override
  String noCategorySection(String category) {
    return 'No $category right now.';
  }

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get verifyEmailSentTo => 'We sent a verification link to';

  @override
  String get verifyEmailInstructions => 'Open the link, then come back here and tap the button below. Check your Spam folder if you cannot find it.';

  @override
  String get iVerified => 'I\'ve verified my email';

  @override
  String get resendEmail => 'Resend email';

  @override
  String resendEmailIn(int seconds) {
    return 'Resend email (${seconds}s)';
  }

  @override
  String get notVerifiedYet => 'Your email is not verified yet. Open the link in the email, then try again.';

  @override
  String get verificationEmailSent => 'Email sent. Check your inbox and your Spam folder.';

  @override
  String get logOut => 'Log out';

  @override
  String get errUsernameTaken => 'This username is already taken.';

  @override
  String get errRegisterFailed => 'Could not create the account. Please try another username.';

  @override
  String get errEmailInUse => 'This email is already registered.';

  @override
  String get errInvalidEmail => 'Please enter a valid email address.';

  @override
  String get errWeakPassword => 'Password should be at least 6 characters.';

  @override
  String get errInvalidLogin => 'Incorrect email or password.';

  @override
  String get errNetwork => 'No internet connection. Please check and try again.';

  @override
  String get errTooManyRequests => 'Too many attempts. Please wait a moment and try again.';

  @override
  String get errSendFailed => 'Could not send the email. Please try again.';

  @override
  String get errAuthFailed => 'Authentication failed. Please try again.';

  @override
  String get errUnknown => 'Something went wrong. Please try again.';

  @override
  String get appName => 'FoodShare';

  @override
  String get tagline => 'Reduce waste, share meals';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get username => 'Username';

  @override
  String get usernameHelper => 'Shown on your profile. Letters, numbers, _';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get phoneHelper => 'Private. Not shown to other users.';

  @override
  String get logIn => 'Log In';

  @override
  String get register => 'Register';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get noAccountRegister => 'Don\'t have an account? Register';

  @override
  String get haveAccountLogIn => 'Already have an account? Log In';

  @override
  String get createAccount => 'Create Account';

  @override
  String get joinCommunity => 'Join the FoodShare community';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get bahasaMalaysia => 'Bahasa Malaysia';

  @override
  String get enterEmailFirst => 'Enter your email first, then tap \'Forgot Password\'.';

  @override
  String resetLinkSent(String email) {
    return 'Password reset link sent to $email';
  }

  @override
  String get fillAllFields => 'Please fill in all the fields.';

  @override
  String get usernameInvalid => 'Username must be 3-20 characters: letters, numbers or _ only.';

  @override
  String get phoneInvalid => 'Enter a valid phone number, for example 0123456789.';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters.';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match.';

  @override
  String registerSuccess(String email) {
    return 'Account created! We sent a verification link to $email. Verify it (check Spam too), then log in.';
  }
}
