import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
import 'package:patient_appointment_app/features/appointments/search_appointments_screen.dart';
import 'package:patient_appointment_app/features/appointments/appointment_details_screen.dart';
import 'package:patient_appointment_app/features/appointments/schedule_appointment_screen.dart';
class AppointmentsTab extends ConsumerStatefulWidget {
  const AppointmentsTab({super.key});
  @override
  ConsumerState<AppointmentsTab> createState() => _AppointmentsTabState();
}
class _AppointmentsTabState extends ConsumerState<AppointmentsTab> {
  int _selectedTabIndex = 0;
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.invalidate(upcomingAppointmentsProvider);
      ref.invalidate(missedAppointmentsProvider);
      ref.invalidate(completedAppointmentsProvider);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppBar(
              backgroundColor: AppColors.primary,
              elevation: 0,
              title: const Text(
                'Appointments',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    ref.invalidate(upcomingAppointmentsProvider);
                    ref.invalidate(missedAppointmentsProvider);
                    ref.invalidate(completedAppointmentsProvider);
                  },
                  icon: const Icon(
                    Icons.refresh,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SearchAppointmentsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.search,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Expanded(child: _buildTab('Upcoming', 0)),
                  Expanded(child: _buildTab('Missed', 1)),
                  Expanded(child: _buildTab('Completed', 2)),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border(
                  top: BorderSide(color: Colors.grey[200]!),
                  bottom: BorderSide(color: Colors.grey[200]!),
                ),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'Today',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  List<Appointment> appointments = [];
                  ref.watch(allAppointmentsProvider);
                  switch (_selectedTabIndex) {
                    case 0: // Upcoming
                      appointments = ref.watch(upcomingAppointmentsProvider);
                      break;
                    case 1: // Missed
                      appointments = ref.watch(missedAppointmentsProvider);
                      break;
                    case 2: // Completed
                      appointments = ref.watch(completedAppointmentsProvider);
                      break;
                  }
                  if (appointments.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _getEmptyIcon(),
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _getEmptyMessage(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _getEmptySubMessage(),
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(upcomingAppointmentsProvider);
                      ref.invalidate(missedAppointmentsProvider);
                      ref.invalidate(completedAppointmentsProvider);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: appointments.length,
                      itemBuilder: (context, index) {
                        final appointment = appointments[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AppointmentDetailsScreen(
                                  appointment: appointment,
                                ),
                              ),
                            );
                          },
                          child: _buildAppointmentItem(appointment),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            if (_selectedTabIndex == 0) // Only show for upcoming tab
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        builder: (context) => Container(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'View Past Appointments',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ListTile(
                                leading: Icon(Icons.event_busy, color: Colors.red[400]),
                                title: const Text('Missed Appointments'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _switchToTab(1); // Switch to Missed tab
                                },
                              ),
                              ListTile(
                                leading: Icon(Icons.event_available, color: Colors.green[400]),
                                title: const Text('Completed Appointments'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _switchToTab(2); // Switch to Completed tab
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'View past appointments >',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: Consumer(
        builder: (context, ref, child) {
          final hiveService = ref.watch(hiveServiceProvider);
          final isAdmin = hiveService.isAdmin;
          if (isAdmin) return const SizedBox.shrink();
          return FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ScheduleAppointmentScreen(),
                ),
              );
            },
            backgroundColor: AppColors.primary,
            child: const Icon(
              Icons.add,
              color: Colors.white,
              size: 30,
            ),
          );
        },
      ),
    );
  }
  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppColors.primary : Colors.grey[600],
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              height: 2,
              width: isSelected ? 40 : 0,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildAppointmentItem(Appointment appointment) {
    final hiveService = ref.read(hiveServiceProvider);
    final isAdmin = hiveService.isAdmin;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Icon(
              isAdmin ? Icons.person : Icons.medical_services,
              color: AppColors.primary,
              size: 25,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAdmin ? appointment.patientName : appointment.doctorName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (isAdmin) ...[
                      Text(
                        '${appointment.patientAge} years',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 1,
                        height: 12,
                        color: Colors.grey[400],
                      ),
                    ] else ...[
                      Consumer(
                        builder: (context, ref, child) {
                          final doctor = ref.read(hiveServiceProvider).getDoctorById(appointment.doctorId);
                          final specialty = doctor?.specialty ?? 'Doctor';
                          return Text(
                            _shortenSpecialty(specialty),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          );
                        },
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 1,
                        height: 12,
                        color: Colors.grey[400],
                      ),
                    ],
                    Text(
                      _formatTime(appointment.startTime),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _getStatusColor(appointment.status),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: Colors.grey[600],
            ),
            onSelected: (value) {
              switch (value) {
                case 'reschedule':
                  _handleReschedule(appointment);
                  break;
                case 'cancel':
                  _handleCancel(appointment);
                  break;
                case 'details':
                  _handleViewDetails(appointment);
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'details',
                child: Text('View Details'),
              ),
              if (appointment.status == AppointmentStatus.pending)
                const PopupMenuItem<String>(
                  value: 'reschedule',
                  child: Text('Reschedule'),
                ),
              if (appointment.status == AppointmentStatus.pending)
                const PopupMenuItem<String>(
                  value: 'cancel',
                  child: Text('Cancel'),
                ),
            ],
          ),
        ],
      ),
    );
  }
  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '${displayHour.toString().padLeft(2, '0')}.${minute.toString().padLeft(2, '0')} $period';
  }
  String _shortenSpecialty(String specialty) {
    final specialtyMap = {
      'Dermatology': 'Derma',
      'Dermatologist': 'Derma',
      'Cardiology': 'Cardio',
      'Cardiologist': 'Cardio',
      'Orthopedics': 'Ortho',
      'Orthopedic': 'Ortho',
      'Pediatrics': 'Pediatric',
      'Pediatrician': 'Pediatric',
      'Gynecology': 'Gyneco',
      'Gynecologist': 'Gyneco',
      'Neurology': 'Neuro',
      'Neurologist': 'Neuro',
      'Ophthalmology': 'Eye',
      'Ophthalmologist': 'Eye',
      'Otolaryngology': 'ENT',
      'Psychiatry': 'Psych',
      'Psychiatrist': 'Psych',
    };
    return specialtyMap[specialty] ?? specialty;
  }
  void _switchToTab(int tabIndex) {
    setState(() {
      _selectedTabIndex = tabIndex;
    });
  }
  void _handleViewDetails(Appointment appointment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AppointmentDetailsScreen(
          appointment: appointment,
        ),
      ),
    );
  }
  void _handleReschedule(Appointment appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Appointment'),
        content: Text('Reschedule appointment with ${appointment.doctorName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AppointmentDetailsScreen(
                    appointment: appointment,
                  ),
                ),
              );
            },
            child: const Text('Reschedule'),
          ),
        ],
      ),
    );
  }
  void _handleCancel(Appointment appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: Text('Are you sure you want to cancel your appointment with ${appointment.doctorName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final hiveService = ref.read(hiveServiceProvider);
                final canceledAppointment = appointment.copyWith(
                  status: AppointmentStatus.canceled,
                );
                await hiveService.updateAppointment(canceledAppointment);
                ref.invalidate(upcomingAppointmentsProvider);
                ref.invalidate(completedAppointmentsProvider);
                ref.invalidate(missedAppointmentsProvider);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Appointment canceled successfully'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error canceling appointment: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: Text(
              'Yes, Cancel',
              style: TextStyle(color: Colors.red[700]),
            ),
          ),
        ],
      ),
    );
  }
  IconData _getEmptyIcon() {
    switch (_selectedTabIndex) {
      case 0:
        return Icons.event_available;
      case 1:
        return Icons.event_busy;
      case 2:
        return Icons.event_note;
      default:
        return Icons.event_available;
    }
  }
  String _getEmptyMessage() {
    switch (_selectedTabIndex) {
      case 0:
        return 'No upcoming appointments';
      case 1:
        return 'No missed appointments';
      case 2:
        return 'No completed appointments';
      default:
        return 'No appointments';
    }
  }
  String _getEmptySubMessage() {
    switch (_selectedTabIndex) {
      case 0:
        return 'You have no upcoming appointments scheduled.\nTap the + button to book a new appointment.';
      case 1:
        return 'Great! You haven\'t missed any appointments.\nKeep up the good work!';
      case 2:
        return 'No completed appointments yet.\nYour completed appointments will appear here.';
      default:
        return 'No appointments found.';
    }
  }
  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.approved:
        return AppColors.primary;
      case AppointmentStatus.completed:
        return Colors.green;
      case AppointmentStatus.declined:
        return Colors.red;
      case AppointmentStatus.canceled:
        return Colors.grey;
    }
  }
}
