<div align="center">
  <h1>🩸 LifeDrops - Flutter Blood Donation App</h1>
  <p>A comprehensive, real-time blood donation application connecting donors with those in need seamlessly.</p>
</div>

## 📖 Overview

LifeDrops is a production-ready, feature-rich Flutter application designed to bridge the gap between blood donors and recipients. The app streamlines the process of finding nearby blood donors, managing donation requests, and tracking a donor's availability. It integrates Firebase for real-time data synchronization and location-based services via Geolocator.

This project was built with a strong emphasis on clean UI/UX, robust state management, and scalable modular architecture, reflecting professional industry standards for mobile application development.

## ✨ Key Features

*   **Real-time Geolocation Matching:** Search for donors nearby using precise GPS coordinates, utilizing Haversine formulas to measure proximity.
*   **Donor Registration & Management:** Secure registration flow with 5-digit PIN authentication.
*   **Active Requests Tracking:** View real-time pending, accepted, and completed requests.
*   **Push Notifications (FCM):** Instant alert to nearby donors when a blood request is made.
*   **Donor Calendar UI:** Visually track donation history and check eligibility dates.
*   **Scalable State Management:** Implemented via `Provider` to handle global state gracefully.

## 🛠️ Tech Stack & Architecture

**Frontend:**
*   **Framework:** Flutter (Dart)
*   **State Management:** Provider
*   **UI/UX:** Material 3, Custom Theming (AppColors, AppTextStyles)
*   **Calendar:** table_calendar

**Backend / Services:**
*   **Database:** Firebase Cloud Firestore
*   **Authentication:** Firebase Auth (Custom PIN-based)
*   **Push Notifications:** Firebase Cloud Messaging (FCM)
*   **Location Services:** Geolocator, Geocoding

**Architecture Approach:**
*   `screens/`: Modular, feature-specific UI layers.
*   `services/`: Encapsulated backend interactions (`FirestoreService`, `NotificationService`, `LocationService`).
*   `models/`: Strictly typed Dart data models mapping to Firestore schemas.
*   `providers/`: App-level state abstraction.
*   `utils/` / `widgets/`: Reusable, scalable core components.

## 🚀 Getting Started

### Prerequisites
*   Flutter SDK (v3.11.4 or higher)
*   Dart SDK
*   Android Studio / VS Code
*   A connected physical Android device (or emulator)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/blood_donation_app_flutter.git
   cd blood_donation_app_flutter
   ```

2. **Fetch Dependencies:**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup:**
   * Create a project on [Firebase Console](https://console.firebase.google.com/).
   * Register the Android/iOS application and download the `google-services.json` / `GoogleService-Info.plist` files into their respective directories.
   * Enable Firestore, Authentication, and Firebase Cloud Messaging.

4. **Run the App:**
   ```bash
   flutter run
   ```

## 📱 Build a Release Version (Android)

To compile a highly optimized, tree-shaken APK for physical Android devices:
```bash
flutter build apk --release
```
The output will be found at `build/app/outputs/flutter-apk/app-release.apk`.

## 📸 Screenshots
*(Add paths to your screenshots here after uploading to GitHub to showcase the UI! Example placeholder below)*
<p align="center">
  <img src="https://via.placeholder.com/200x400.png?text=Dashboard" alt="Dashboard" width="200"/>
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="https://via.placeholder.com/200x400.png?text=Request+Blood" alt="Request Blood" width="200"/>
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="https://via.placeholder.com/200x400.png?text=Donor+Map" alt="Location Setup" width="200"/>
</p>

## 🛡️ License

This project is open-source and available under the [MIT License](LICENSE). 

---

*Thank you for reviewing my work! Feel free to reach out via GitHub if you have any questions about the architecture or implementation details.*
