# Turf War - Street Racing Game

This is a Flutter mobile game where you physically run to draw lines on the map. Closing a loop creates a territory (Dominion) owned by you.

## Getting Started

Since the project structure was created manually, you first need to generate the platform-specific folders (Android, iOS, Web, Windows).

1.  **Initialize Platform Code**:
    Open your terminal in this folder and run:
    ```bash
    flutter create . --org com.antigravity --project-name turf_war
    ```

2.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Configure Permissions (Android)**:
    Open `android/app/src/main/AndroidManifest.xml` and add the following permissions inside the `<manifest>` tag:
    ```xml
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    
    ```

    Also, for Map tiles to load, ensure you have Internet permission (usually added by default):
    ```xml
    <uses-permission android:name="android.permission.INTERNET" />
    ```

4.  **Configure Permissions (iOS)**:
    Open `ios/Runner/Info.plist` and add:
    ```xml
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>We need your location to track your run and draw territories.</string>
    <key>NSLocationAlwaysUsageDescription</key>
    <string>We need your location to track your run and draw territories.</string>
    ```

5.  **Run the App**:
    *   **Mobile**: Connect a device or start an emulator and run:
        ```bash
        flutter run
        ```
    *   **Web (Easier for testing logic)**:
        ```bash
        flutter run -d chrome
        ```
        *Note: On Web, location requires HTTPS context or localhost, and browser permissions.*
    
## Features Implemented
- **Real-time GPS Tracking**: Your path is drawn on the map as you move.
- **Territory Capture**: If you return to your starting point (close the loop), the area is filled with your color and added to your score.
- **Leaderboard**: A mock leaderboard to show ranking.
- **Color Customization**: Pick your runner color.

## Online Multiplayer Note
Currently, the backend is mocked for immediate testing. To enable real-time multiplayer:
1.  Set up a Firebase project.
2.  Uncomment `firebase_core` and `cloud_firestore` in `pubspec.yaml`.
3.  Implement the `FirestoreService` to sync `GameState` territories.
