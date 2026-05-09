# SmartStick Caregiver Companion

## 🚀 Quick Start (Flutter Setup)

1. **Install Flutter**
   - Follow the official guide for Windows: https://flutter.dev/docs/get-started/install/windows
   - After installation, run:
   ```
   flutter doctor
   ```
   Ensure there are no errors (especially Android toolchain and VS Code/Android Studio). 

2. **Clone the repository** (if not already in the folder):
   ```
   git clone <your-repo-url> SmartStick
   cd SmartStick
   ```

3. **Add Firebase configuration**
   - Create a Firebase project (https://console.firebase.google.com).
   - Enable **Authentication**, **Firestore**, and **Cloud Messaging**.
   - Download `google-services.json` and place it in `android/app/`.
   - For iOS, add `GoogleService-Info.plist` to `ios/Runner/` (if you plan to build iOS).

4. **Configure Google Maps API key**
   - Obtain a Maps API key from Google Cloud Console.
   - Add the key to `android/app/src/main/AndroidManifest.xml` inside the `<application>` tag:
   ```xml
   <meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_API_KEY"/>
   ```
   - (Optional) For iOS, add the key to `AppDelegate.swift`.

5. **Install Dart/Flutter dependencies**
   ```
   flutter pub get
   ```

6. **Run the app**
   ```
   flutter run
   ```
   - Select a connected Android emulator/device.
   - The app will launch to the login screen. Use the **Sign Up** flow to create a caregiver account.

## 📂 Project Structure Overview
```
lib/
├─ main.dart                # App entry point, Firebase init, Provider setup
├─ theme/                   # AppTheme with dark colors, typography
├─ models/                  # DeviceModel, AlertModel, CaregiverModel
├─ services/                # AuthService, DeviceService, NotificationService
├─ screens/                 # LoginScreen, DashboardScreen, PairDeviceScreen, AlertsScreen, SettingsScreen, MapScreen, EmergencyAlertScreen
├─ widgets/                 # Reusable UI components (SOSButton, StatusCard, AlertListItem)
└─ providers/               # AppProvider (global state management)
```

## 🛠️ Development Tips
- **Hot Reload**: Press `r` in the console after changes for instant UI updates.
- **Debugging**: Use `flutter logs` to view console output.
- **Testing**: Mock device streams in `DeviceService` for unit tests.
- **FCM**: Ensure the device token is registered in Firestore under `users/{uid}/fcmToken`.

## 📜 License
MIT – feel free to modify and adapt.
