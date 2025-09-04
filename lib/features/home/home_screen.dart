import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/features/home/tabs/appointments_tab.dart';
import 'package:patient_appointment_app/features/patients/patient_list_screen.dart';
import 'package:patient_appointment_app/features/home/tabs/profile_tab.dart';
import 'package:patient_appointment_app/features/doctors/search_doctors_screen.dart';
import 'package:patient_appointment_app/features/admin/doctor_admin_screen.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    final hiveService = ref.watch(hiveServiceProvider);
    final isAdmin = hiveService.isAdmin;
    final List<Widget> screens = isAdmin 
        ? [
            const AppointmentsTab(), // Doctor's appointments management
            const PatientListScreen(), // Patient list for doctor
            const DoctorAdminScreen(), // Admin panel for approving appointments
            const ProfileTab(), // Profile settings
          ]
        : [
            const AppointmentsTab(), // Patient's appointments
            const SearchDoctorsScreen(), // Search for doctors
            const ProfileTab(), // Profile settings
          ];
    final List<BottomNavigationBarItem> navItems = isAdmin
        ? const [
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Appointments',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              label: 'Patients',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.admin_panel_settings_outlined),
              label: 'Admin Panel',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ]
        : const [
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'My Appointments',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'Find Doctors',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ];
    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: navItems,
      ),
    );
  }
}
