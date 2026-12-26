// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get pickDateTime => 'Pilih tarikh dan masa';

  @override
  String get errCustomExpiryRequired => 'Sila pilih tarikh dan masa untuk tempoh tamat tersuai.';

  @override
  String get errCustomExpiryPast => 'Masa tamat mestilah sekurang-kurangnya 10 minit dari sekarang.';

  @override
  String get shareFood => 'Kongsi Makanan';

  @override
  String get editPost => 'Edit Siaran';

  @override
  String get addPhoto => 'Tambah gambar';

  @override
  String get labelCategory => 'Kategori';

  @override
  String get labelPrice => 'Harga (RM)';

  @override
  String get priceHint => 'cth. 3.50';

  @override
  String get labelTitle => 'Tajuk';

  @override
  String get titleHint => 'cth. Sisa piza daripada acara';

  @override
  String get labelLocation => 'Lokasi';

  @override
  String get locationHint => 'cth. Berhampiran Dewan Kuliah, Blok A';

  @override
  String get pickupLocation => 'Lokasi pengambilan';

  @override
  String get locationOther => 'Lain-lain (taip di bawah)';

  @override
  String get locationNoteHint => 'Butiran tambahan (pilihan), cth. di sebelah papan kenyataan';

  @override
  String get openInMaps => 'Buka dalam Peta';

  @override
  String get useMyLocation => 'Guna lokasi semasa saya';

  @override
  String get locationPinned => 'Lokasi telah ditanda (tekan untuk kemas kini)';

  @override
  String get gpsPrivacyNote => 'Guna ini hanya jika anda berada di tempat pengambilan. Orang lain akan nampak pin ini.';

  @override
  String get errLocationOff => 'Sila hidupkan lokasi (GPS) pada telefon anda.';

  @override
  String get errLocationDenied => 'Kebenaran lokasi ditolak. Anda boleh taip nama tempat sebaliknya.';

  @override
  String get errLocationFailed => 'Tidak dapat mendapatkan lokasi anda. Sila cuba lagi atau taip nama tempat.';

  @override
  String get labelExpiry => 'Tamat dalam';

  @override
  String get opt2Hours => '2 jam';

  @override
  String get opt4Hours => '4 jam';

  @override
  String get optEndOfToday => 'Hujung hari ini';

  @override
  String get optCustom => 'Tersuai';

  @override
  String get postButton => 'Siarkan';

  @override
  String get saveChanges => 'Simpan Perubahan';

  @override
  String get labelStatus => 'Status';

  @override
  String get errTitleLocation => 'Sila isi tajuk dan lokasi.';

  @override
  String get errPriceRequired => 'Sila masukkan harga lebih daripada 0 untuk makanan diskaun.';

  @override
  String get errImageUpload => 'Muat naik gambar gagal. Cuba lagi.';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuDelete => 'Padam';

  @override
  String get menuReport => 'Laporkan';

  @override
  String get reportTitle => 'Mengapa anda melaporkan siaran ini?';

  @override
  String get reasonSpam => 'Spam atau siaran palsu';

  @override
  String get reasonWrongInfo => 'Maklumat salah';

  @override
  String get reasonInappropriate => 'Kandungan tidak sesuai';

  @override
  String get reasonFinished => 'Makanan sudah habis';

  @override
  String get reportThanks => 'Terima kasih, laporan anda telah dihantar kepada admin.';

  @override
  String get errReportOwn => 'Anda tidak boleh melaporkan siaran sendiri.';

  @override
  String get errAlreadyReported => 'Anda sudah melaporkan siaran ini.';

  @override
  String get errReportFailed => 'Laporan tidak dapat dihantar. Sila cuba lagi.';

  @override
  String get errLoginFirst => 'Sila log masuk dahulu.';

  @override
  String expiresAt(String time) {
    return 'Tamat: $time';
  }

  @override
  String get unknownUser => 'Pengguna tidak dikenali';

  @override
  String get noRatingsYet => 'Belum ada penilaian';

  @override
  String get profileTitle => 'Profil';

  @override
  String get myProfile => 'Profil Saya';

  @override
  String get myPosts => 'Siaran Saya';

  @override
  String get noPostsYet => 'Anda belum menyiarkan apa-apa.';

  @override
  String get viewPublicProfile => 'Lihat profil awam saya';

  @override
  String get rateUser => 'Nilai pengguna ini';

  @override
  String get editMyRating => 'Edit penilaian saya';

  @override
  String ratingSummary(String average, int count) {
    return '$average daripada 5  •  $count penilaian';
  }

  @override
  String reviewsTitle(int count) {
    return 'Ulasan ($count)';
  }

  @override
  String get noReviewsYet => 'Belum ada ulasan.';

  @override
  String activePostsTitle(int count) {
    return 'Siaran aktif ($count)';
  }

  @override
  String get noActivePosts => 'Tiada siaran aktif buat masa ini.';

  @override
  String get profileUnavailable => 'Profil ini tidak tersedia.';

  @override
  String get rateSheetSubtitle => 'Penilaian anda membantu orang lain mempercayai mereka yang berkongsi makanan.';

  @override
  String get tapStarFirst => 'Sila tekan satu bintang dahulu.';

  @override
  String get commentHint => 'Tambah komen (pilihan)';

  @override
  String get saveRating => 'Simpan penilaian';

  @override
  String get removeMyRating => 'Padam penilaian saya';

  @override
  String get ratingSaved => 'Terima kasih! Penilaian anda telah disimpan.';

  @override
  String get ratingRemoved => 'Penilaian anda telah dipadam.';

  @override
  String get errRatingSelf => 'Anda tidak boleh menilai diri sendiri.';

  @override
  String get errChooseStars => 'Sila pilih 1 hingga 5 bintang.';

  @override
  String get errRatingFailed => 'Penilaian tidak dapat disimpan. Sila cuba lagi.';

  @override
  String get errRatingRemoveFailed => 'Penilaian tidak dapat dipadam. Sila cuba lagi.';

  @override
  String get navHome => 'Utama';

  @override
  String get navAdd => 'Tambah';

  @override
  String get navProfile => 'Profil';

  @override
  String get greeting => 'Hai 👋';

  @override
  String greetingNamed(String name) {
    return 'Hai, $name 👋';
  }

  @override
  String get homeSubtitle => 'Apa yang ada hari ini?';

  @override
  String get searchHint => 'Cari makanan atau lokasi';

  @override
  String get seeAll => 'Semua >';

  @override
  String get filterAll => 'Semua';

  @override
  String get catFree => 'Makanan Percuma';

  @override
  String get catDiscount => 'Makanan Diskaun';

  @override
  String get statusAvailable => 'Tersedia';

  @override
  String get statusLimited => 'Terhad';

  @override
  String get statusFinished => 'Habis';

  @override
  String get free => 'Percuma';

  @override
  String get discount => 'Diskaun';

  @override
  String get expired => 'Tamat tempoh';

  @override
  String expiresInDays(int days) {
    return 'Tamat dalam $days hari';
  }

  @override
  String expiresInHoursMinutes(int hours, int minutes) {
    return 'Tamat dalam ${hours}j ${minutes}m';
  }

  @override
  String expiresInMinutes(int minutes) {
    return 'Tamat dalam ${minutes}m';
  }

  @override
  String get noFoodYet => 'Belum ada makanan disiarkan.\nJadilah yang pertama berkongsi!';

  @override
  String noCategoryNow(String category) {
    return 'Tiada $category buat masa ini.\nSemak semula nanti!';
  }

  @override
  String noResultsFor(String query) {
    return 'Tiada hasil untuk \"$query\".';
  }

  @override
  String noCategorySection(String category) {
    return 'Tiada $category buat masa ini.';
  }

  @override
  String get verifyEmailTitle => 'Sahkan e-mel anda';

  @override
  String get verifyEmailSentTo => 'Kami telah menghantar pautan pengesahan ke';

  @override
  String get verifyEmailInstructions => 'Buka pautan itu, kemudian kembali ke sini dan tekan butang di bawah. Semak folder Spam jika anda tidak menjumpainya.';

  @override
  String get iVerified => 'Saya telah mengesahkan e-mel saya';

  @override
  String get resendEmail => 'Hantar semula e-mel';

  @override
  String resendEmailIn(int seconds) {
    return 'Hantar semula e-mel (${seconds}s)';
  }

  @override
  String get notVerifiedYet => 'E-mel anda belum disahkan. Buka pautan dalam e-mel, kemudian cuba lagi.';

  @override
  String get verificationEmailSent => 'E-mel dihantar. Semak peti masuk dan folder Spam anda.';

  @override
  String get logOut => 'Log keluar';

  @override
  String get errUsernameTaken => 'Nama pengguna ini sudah digunakan.';

  @override
  String get errRegisterFailed => 'Akaun tidak dapat dicipta. Sila cuba nama pengguna lain.';

  @override
  String get errEmailInUse => 'E-mel ini sudah didaftarkan.';

  @override
  String get errInvalidEmail => 'Sila masukkan alamat e-mel yang sah.';

  @override
  String get errWeakPassword => 'Kata laluan mestilah sekurang-kurangnya 6 aksara.';

  @override
  String get errInvalidLogin => 'E-mel atau kata laluan tidak betul.';

  @override
  String get errNetwork => 'Tiada sambungan internet. Sila semak dan cuba lagi.';

  @override
  String get errTooManyRequests => 'Terlalu banyak percubaan. Sila tunggu sebentar dan cuba lagi.';

  @override
  String get errSendFailed => 'E-mel tidak dapat dihantar. Sila cuba lagi.';

  @override
  String get errAuthFailed => 'Pengesahan gagal. Sila cuba lagi.';

  @override
  String get errUnknown => 'Sesuatu telah berlaku. Sila cuba lagi.';

  @override
  String get appName => 'FoodShare';

  @override
  String get tagline => 'Kurangkan pembaziran, kongsi makanan';

  @override
  String get email => 'E-mel';

  @override
  String get password => 'Kata laluan';

  @override
  String get confirmPassword => 'Sahkan kata laluan';

  @override
  String get fullName => 'Nama penuh';

  @override
  String get username => 'Nama pengguna';

  @override
  String get usernameHelper => 'Dipaparkan pada profil anda. Huruf, nombor, _';

  @override
  String get phoneNumber => 'Nombor telefon';

  @override
  String get phoneHelper => 'Peribadi. Tidak dipaparkan kepada pengguna lain.';

  @override
  String get logIn => 'Log Masuk';

  @override
  String get register => 'Daftar';

  @override
  String get forgotPassword => 'Lupa kata laluan?';

  @override
  String get noAccountRegister => 'Belum ada akaun? Daftar';

  @override
  String get haveAccountLogIn => 'Sudah ada akaun? Log Masuk';

  @override
  String get createAccount => 'Cipta Akaun';

  @override
  String get joinCommunity => 'Sertai komuniti FoodShare';

  @override
  String get language => 'Bahasa';

  @override
  String get english => 'English';

  @override
  String get bahasaMalaysia => 'Bahasa Malaysia';

  @override
  String get enterEmailFirst => 'Masukkan e-mel anda dahulu, kemudian tekan \'Lupa kata laluan?\'.';

  @override
  String resetLinkSent(String email) {
    return 'Pautan tetapan semula kata laluan telah dihantar ke $email';
  }

  @override
  String get fillAllFields => 'Sila isi semua ruangan.';

  @override
  String get usernameInvalid => 'Nama pengguna mesti 3-20 aksara: huruf, nombor atau _ sahaja.';

  @override
  String get phoneInvalid => 'Masukkan nombor telefon yang sah, contohnya 0123456789.';

  @override
  String get passwordTooShort => 'Kata laluan mestilah sekurang-kurangnya 6 aksara.';

  @override
  String get passwordsDontMatch => 'Kata laluan tidak sepadan.';

  @override
  String registerSuccess(String email) {
    return 'Akaun dicipta! Kami telah menghantar pautan pengesahan ke $email. Sahkan e-mel anda (semak juga folder Spam), kemudian log masuk.';
  }
}
