import '../models/post_model.dart';
import 'app_localizations.dart';

extension AppLocalizationsHelpers on AppLocalizations {
  String authError(String code) {
    switch (code) {
      case 'username-taken':
        return errUsernameTaken;
      case 'register-failed':
        return errRegisterFailed;
      case 'email-already-in-use':
        return errEmailInUse;
      case 'invalid-email':
        return errInvalidEmail;
      case 'weak-password':
        return errWeakPassword;
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return errInvalidLogin;
      case 'network-request-failed':
        return errNetwork;
      case 'too-many-requests':
        return errTooManyRequests;
      case 'send-failed':
        return errSendFailed;
      case 'auth-failed':
        return errAuthFailed;
      default:
        return errUnknown;
    }
  }

  String serviceError(String code) {
    switch (code) {
      case 'login-first':
        return errLoginFirst;
      case 'own-post':
        return errReportOwn;
      case 'already-reported':
        return errAlreadyReported;
      case 'report-failed':
        return errReportFailed;
      case 'rate-self':
        return errRatingSelf;
      case 'choose-stars':
        return errChooseStars;
      case 'rating-failed':
        return errRatingFailed;
      case 'rating-remove-failed':
        return errRatingRemoveFailed;
      default:
        return errUnknown;
    }
  }

  String statusLabel(String status) {
    switch (status) {
      case 'Available':
        return statusAvailable;
      case 'Limited':
        return statusLimited;
      case 'Finished':
        return statusFinished;
      default:
        return status;
    }
  }

  String categoryLabel(String category) {
    switch (category) {
      case 'Free Food':
        return catFree;
      case 'Discount Food':
        return catDiscount;
      case 'All':
        return filterAll;
      default:
        return category;
    }
  }

  String expiryOptionLabel(String option) {
    switch (option) {
      case '2 hours':
        return opt2Hours;
      case '4 hours':
        return opt4Hours;
      case 'End of today':
        return optEndOfToday;
      case 'Custom':
        return optCustom;
      default:
        return option;
    }
  }

  String reasonLabel(String reason) {
    switch (reason) {
      case 'Spam or fake post':
        return reasonSpam;
      case 'Wrong information':
        return reasonWrongInfo;
      case 'Inappropriate content':
        return reasonInappropriate;
      case 'Food already finished':
        return reasonFinished;
      default:
        return reason;
    }
  }

  String priceBadge(Post post) {
    if (post.category == 'Free Food') return free;
    if (post.price > 0) return 'RM ${post.price.toStringAsFixed(2)}';
    return discount;
  }

  String timeLeftText(Post post) {
    if (post.isExpired) return expired;
    final diff = post.expiryTime.toDate().difference(DateTime.now());
    if (diff.inHours >= 24) return expiresInDays(diff.inDays);
    if (diff.inHours >= 1) {
      return expiresInHoursMinutes(diff.inHours, diff.inMinutes % 60);
    }
    return expiresInMinutes(diff.inMinutes);
  }
}