# FoodShare

FoodShare is an Android mobile app that helps the UPSI Tanjung Malim campus community share surplus food instead of throwing it away. Students and vendors can post free or discounted food, and others nearby can find it before it expires.

Final Year Project, Bachelor of Software Engineering, Universiti Pendidikan Sultan Idris (UPSI).

**Author:** Nur Izzati Binti Md Rajmi 
**Supervisor:** Prof. Dr. Bahbibi

## Features

- Register with username, phone number and email; log in only after verifying your email
- Post food with a photo, category, location, expiry time and price (Free Food or Discount Food)
- Browse posts in real time, with search and category filters
- Edit, delete and update availability (Available, Limited, Finished)
- Posts are marked as finished automatically when they expire
- Report a post; at 3 reports it is hidden for admin review
- Rate other users with stars and view their public profile
- English and Bahasa Malaysia language option
- Admin dashboard to monitor posts, review reports, and restore or remove posts
- Push notifications for new posts (in progress)

## Tech Stack

| Part | Technology |
|---|---|
| App | Flutter (Dart) |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Image hosting | Cloudinary (only the image URL is stored in Firestore) |
| Notifications | Firebase Cloud Messaging with a free Cloudflare Worker sender |

The project uses only free-tier services.

## Getting Started

1. Install Flutter and an Android device or emulator.
2. Clone this repository and run `flutter pub get`.
3. Create your own Firebase project and run `flutterfire configure` to generate `lib/firebase_options.dart`.
4. Enable Email/Password sign-in and create a Firestore database in Firebase.
5. Set your own Cloudinary cloud name and unsigned upload preset in the upload code.
6. Run the app with `flutter run`.

## Documentation

The Software Requirements Specification (SRS), Software Design Document (SDD) and report are submitted separately as part of the FYP.

## Status

Under active development as part of FYP.