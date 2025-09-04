import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/models/doctor.dart';
import 'package:patient_appointment_app/data/models/patient.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
import 'package:patient_appointment_app/features/splash/splash_screen.dart';
import 'package:patient_appointment_app/features/onboarding/onboarding1.dart';
import 'package:patient_appointment_app/features/onboarding/onboarding2.dart';
import 'package:patient_appointment_app/features/onboarding/onboarding3.dart';
void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(WorkDayAdapter());
      }
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(AppointmentStatusAdapter());
      }
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(DoctorAdapter());
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(AppointmentAdapter());
      }
      if (!Hive.isAdapterRegistered(4)) {
        Hive.registerAdapter(PatientAdapter());
      }
    } catch (e) {
      rethrow;
    }
    runApp(
      const ProviderScope(
        child: MyApp(),
      ),
    );
  } catch (e) {
    rethrow;
  }
}
class MyApp extends ConsumerWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(hiveInitProvider);
    return MaterialApp(
      title: 'Patient Appointment App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black,
        ),
      ),
      home: const SplashScreen(),
      routes: {
        '/onboarding1': (context) => const Onboarding1Screen(),
        '/onboarding2': (context) => const Onboarding2Screen(),
        '/onboarding3': (context) => const Onboarding3Screen(),
      },
    );
  }
}
