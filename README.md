# Patient Appointment App

A Flutter mobile app for managing doctor appointments. Patients can book appointments with doctors, and doctors can manage their schedules.

## What You Need

Before running this app, make sure you have:

1. **Flutter SDK** - Download from [flutter.dev](https://flutter.dev/docs/get-started/install)
2. **Android Studio** or **VS Code** - For coding and running the app
3. **Android Device** or **iOS Device** - To test the app
4. **Git** - To download the code

## How to Run the App

### Step 1: Get the Code
```bash
git clone <your-repo-url>
cd patient_appointment_app
```

### Step 2: Install Dependencies
```bash
flutter pub get
```

### Step 3: Check if Everything is Ready
```bash
flutter doctor
```
Fix any issues shown in red.

### Step 4: Connect Your Phone
- Turn on "Developer Options" on your Android phone
- Enable "USB Debugging" 
- Connect phone to computer with USB cable

OR use an emulator from Android Studio.

### Step 5: Run the App
```bash
flutter run
```

The app will install and open on your phone!

## App Features

### For Patients:
- Sign up with phone number
- Browse available doctors
- Book appointments
- View upcoming appointments
- Cancel or reschedule appointments
- Get appointment reminders

### For Doctors (Admin Mode):
- View daily schedule
- Approve or decline appointment requests
- Mark appointments as completed
- View patient details
- Manage availability

## App Structure

- **Home Screen** - Shows your appointments
- **Doctors** - Browse and search doctors
- **Profile** - Your account settings
- **Admin Panel** - For doctors to manage appointments

## Test Login

The app comes with sample data. You can:
- Use any phone number to sign in
- Use any 6-digit code for OTP verification
- Switch to "Doctor Mode" in profile settings

## Troubleshooting

**App won't run?**
- Run `flutter clean` then `flutter pub get`
- Make sure your phone is connected: `flutter devices`

**Build errors?**
- Update Flutter: `flutter upgrade`
- Check `flutter doctor` for missing requirements

**App crashes?**
- Check the console for error messages
- Try running on a different device/emulator

## Need Help?

1. Check [Flutter documentation](https://flutter.dev/docs)
2. Look at error messages in the terminal
3. Make sure all dependencies are installed with `flutter pub get`

## Technologies Used

- **Flutter** - Mobile app framework
- **Dart** - Programming language
- **Riverpod** - State management
- **Hive** - Local database
- **Material Design** - UI components