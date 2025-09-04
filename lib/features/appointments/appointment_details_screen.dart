import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
import 'package:patient_appointment_app/features/appointments/widgets/cancel_dialog.dart';
import 'package:patient_appointment_app/features/appointments/widgets/reschedule_dialog.dart';
class AppointmentDetailsScreen extends ConsumerWidget {
  final Appointment appointment;
  const AppointmentDetailsScreen({
    super.key,
    required this.appointment,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hiveService = ref.read(hiveServiceProvider);
    final isAdmin = hiveService.isAdmin;
    final doctor = hiveService.getDoctorById(appointment.doctorId);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              child: Icon(
                isAdmin ? Icons.person : Icons.medical_services,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAdmin ? appointment.patientName : appointment.doctorName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    isAdmin 
                        ? '${appointment.patientAge} yrs'
                        : doctor?.specialty ?? 'Doctor',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Text(
                '${_formatDate(appointment.startTime)} | ${_formatTime(appointment.startTime)}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[800],
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (!isAdmin && appointment.status.canBeCanceled)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      icon: Icons.delete_outline,
                      label: 'Cancel\nAppointment',
                      color: Colors.red,
                      onTap: () {
                        _showCancelDialog(context, ref);
                      },
                    ),
                    if (appointment.status.canBeRescheduled)
                      _buildActionButton(
                        icon: Icons.schedule,
                        label: 'Reschedule\nAppointment',
                        color: Colors.orange,
                        onTap: () {
                          _showRescheduleDialog(context, ref);
                        },
                      ),
                  ],
                ),
              ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAdmin ? 'Patient Details' : 'Appointment Details',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isAdmin) ...[
                    _buildDetailRow('Full Name:', appointment.patientName),
                    _buildDetailRow('Age:', '${appointment.patientAge} years'),
                    _buildDetailRow('Gender:', _getRandomGender()),
                    _buildDetailRow('Phone No:', appointment.patientPhone),
                    _buildDetailRow('Address:', _getRandomAddress()),
                    _buildDetailRow('Medical History:', _getRandomMedicalHistory()),
                  ] else ...[
                    _buildDetailRow('Doctor:', appointment.doctorName),
                    _buildDetailRow('Specialty:', doctor?.specialty ?? 'General'),
                    _buildDetailRow('Phone:', doctor?.phone ?? 'N/A'),
                    _buildDetailRow('Date:', _formatDate(appointment.startTime)),
                    _buildDetailRow('Time:', _formatTime(appointment.startTime)),
                    _buildDetailRow('Status:', appointment.status.displayName),
                    if (appointment.notes != null && appointment.notes!.isNotEmpty)
                      _buildDetailRow('Notes:', appointment.notes!),
                  ],
                ],
              ),
            ),
            if (isAdmin) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Prescriptions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildPrescriptionImage(),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildPrescriptionImage(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
      persistentFooterButtons: isAdmin ? [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Save',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ] : null,
    );
  }
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 12,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildPrescriptionImage() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Icon(
          Icons.description_outlined,
          size: 48,
          color: Colors.grey[400],
        ),
      ),
    );
  }
  String _formatDate(DateTime date) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year.toString().substring(2)}';
  }
  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $period';
  }
  String _getRandomGender() {
    final genders = ['Male', 'Female'];
    return genders[appointment.hashCode % genders.length];
  }
  String _getRandomAddress() {
    final addresses = [
      '2/4 ST, Tilak Road, Dehradun',
      '15A, Civil Lines, New Delhi',
      '45B, MG Road, Bangalore',
      '7, Park Street, Kolkata',
      '23, Marine Drive, Mumbai',
    ];
    return addresses[appointment.hashCode % addresses.length];
  }
  String _getRandomMedicalHistory() {
    final histories = [
      'No significant medical history',
      'Hypertension, Diabetes',
      'Asthma',
      'No previous conditions',
      'Regular checkup',
    ];
    return histories[appointment.hashCode % histories.length];
  }
  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CancelDialog(
        appointment: appointment,
        onCancel: () {
          ref.invalidate(allAppointmentsProvider);
          ref.invalidate(upcomingAppointmentsProvider);
          ref.invalidate(missedAppointmentsProvider);
          ref.invalidate(completedAppointmentsProvider);
          Navigator.pop(context);
        },
      ),
    );
  }
  void _showRescheduleDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => RescheduleAppointmentDialog(
        appointment: appointment,
        onReschedule: () {
          ref.invalidate(allAppointmentsProvider);
          ref.invalidate(upcomingAppointmentsProvider);
          ref.invalidate(missedAppointmentsProvider);
          ref.invalidate(completedAppointmentsProvider);
          Navigator.pop(context);
        },
      ),
    );
  }
}
