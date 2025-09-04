import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/models/doctor.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
import 'package:patient_appointment_app/data/services/validation_service.dart';
import 'package:uuid/uuid.dart';
class ConfirmBookingDialog extends ConsumerStatefulWidget {
  final Doctor doctor;
  final DateTime appointmentDateTime;
  final VoidCallback onConfirm;
  const ConfirmBookingDialog({
    super.key,
    required this.doctor,
    required this.appointmentDateTime,
    required this.onConfirm,
  });
  @override
  ConsumerState<ConfirmBookingDialog> createState() => _ConfirmBookingDialogState();
}
class _ConfirmBookingDialogState extends ConsumerState<ConfirmBookingDialog> {
  final TextEditingController _notesController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
  Future<void> _bookAppointment() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final userPhone = ref.read(userPhoneProvider) ?? '+201000000000';
      final appointment = Appointment.create(
        doctorId: widget.doctor.id,
        doctorName: widget.doctor.name,
        startTime: widget.appointmentDateTime,
        patientPhone: userPhone,
        patientId: 'p${const Uuid().v4().substring(0, 8)}',
        patientName: 'Current User', // In a real app, get from user profile
        patientAge: 30, // In a real app, get from user profile
        notes: _notesController.text,
      );
      final validationService = ref.read(validationServiceProvider);
      final isValid = validationService.validateAppointmentData(
        doctorId: widget.doctor.id,
        startTime: widget.appointmentDateTime,
        patientPhone: userPhone,
      );
      if (!isValid) {
        setState(() {
          _errorMessage = 'This time slot is no longer available.';
          _isLoading = false;
        });
        return;
      }
      await ref.read(hiveServiceProvider).addAppointment(appointment);
      ref.invalidate(upcomingAppointmentsProvider);
      ref.invalidate(allAppointmentsProvider);
      widget.onConfirm();
      if(mounted){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment booked successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to book appointment: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Confirm Appointment',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: const Icon(
                      Icons.person,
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
                          widget.doctor.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.doctor.specialty,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      icon: Icons.calendar_today,
                      title: 'Date',
                      value: DateFormat('EEEE, MMM d, yyyy').format(widget.appointmentDateTime),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      icon: Icons.access_time,
                      title: 'Time',
                      value: DateFormat('h:mm a').format(widget.appointmentDateTime),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      icon: Icons.location_on,
                      title: 'Location',
                      value: 'Medical Center, Cairo',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Notes (optional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  hintText: 'Add any notes for the doctor...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                maxLines: 3,
              ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 16,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _bookAppointment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'Confirm Booking',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 20,
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
