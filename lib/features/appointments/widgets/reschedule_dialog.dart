import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/models/doctor.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
import 'package:patient_appointment_app/data/services/validation_service.dart';
final rescheduleSelectedDateProvider = StateProvider.autoDispose<DateTime>((ref) => DateTime.now());
final rescheduleSelectedTimeSlotProvider = StateProvider.autoDispose<String?>((ref) => null);
class RescheduleAppointmentDialog extends ConsumerStatefulWidget {
  final Appointment appointment;
  final VoidCallback onReschedule;
  const RescheduleAppointmentDialog({
    super.key,
    required this.appointment,
    required this.onReschedule,
  });
  @override
  ConsumerState<RescheduleAppointmentDialog> createState() => _RescheduleAppointmentDialogState();
}
class _RescheduleAppointmentDialogState extends ConsumerState<RescheduleAppointmentDialog> {
  bool _isLoading = false;
  String? _errorMessage;
  int _currentStep = 0; // 0 = date selection, 1 = time selection
  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(rescheduleSelectedDateProvider.notifier).state = tomorrow;
      ref.read(rescheduleSelectedTimeSlotProvider.notifier).state = null;
    });
  }
  Future<void> _rescheduleAppointment() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final selectedDate = ref.read(rescheduleSelectedDateProvider);
      final selectedTimeSlot = ref.read(rescheduleSelectedTimeSlotProvider);
      if (selectedTimeSlot == null) {
        setState(() {
          _errorMessage = 'Please select a time slot';
          _isLoading = false;
        });
        return;
      }
      final timeParts = selectedTimeSlot.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final newDateTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        hour,
        minute,
      );
      final validationService = ref.read(validationServiceProvider);
      final isValid = validationService.validateAppointmentData(
        doctorId: widget.appointment.doctorId,
        startTime: newDateTime,
        patientPhone: widget.appointment.patientPhone,
        excludeAppointmentId: widget.appointment.id, // Exclude current appointment from validation
      );
      if (!isValid) {
        setState(() {
          _errorMessage = 'This time slot is no longer available.';
          _isLoading = false;
        });
        return;
      }
      final updatedAppointment = widget.appointment.copyWith(
        startTime: newDateTime,
        status: AppointmentStatus.pending, // Reset to pending after reschedule
      );
      await ref.read(hiveServiceProvider).updateAppointment(updatedAppointment);
      ref.invalidate(upcomingAppointmentsProvider);
      ref.invalidate(allAppointmentsProvider);
      ref.invalidate(missedAppointmentsProvider);
      ref.invalidate(completedAppointmentsProvider);
      widget.onReschedule();
      if(mounted){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment rescheduled successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to reschedule appointment: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    final doctorAsync = ref.watch(doctorByIdProvider(widget.appointment.doctorId));
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 700, maxWidth: 450),
        padding: const EdgeInsets.all(20),
        child: doctorAsync.when(
          data: (doctor) {
            if (doctor == null) {
              return const Center(child: Text('Doctor not found'));
            }
            return _buildContent(context, doctor);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Text('Error loading doctor: $error'),
          ),
        ),
      ),
    );
  }
  Widget _buildContent(BuildContext context, Doctor doctor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.schedule, color: Colors.orange, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reschedule Appointment',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'with Dr. ${doctor.name}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Current Appointment:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                '${_formatDate(widget.appointment.startTime)} at ${_formatTime(widget.appointment.startTime)}',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildStepIndicator(),
        const SizedBox(height: 20),
        Expanded(
          child: _currentStep == 0 ? _buildDateSelection() : _buildTimeSelection(doctor),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red[700], size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red[700], fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _isLoading ? null : () {
                    setState(() {
                      _currentStep = 0;
                      _errorMessage = null;
                    });
                  },
                  child: const Text('Back'),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleNextButton,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _currentStep == 0 ? AppColors.primary : Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        _currentStep == 0 ? 'Next' : 'Reschedule',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
  Widget _buildStepIndicator() {
    return Row(
      children: [
        _buildStepCircle(1, _currentStep >= 0),
        Expanded(
          child: Container(
            height: 2,
            color: _currentStep >= 1 ? AppColors.primary : Colors.grey[300],
          ),
        ),
        _buildStepCircle(2, _currentStep >= 1),
      ],
    );
  }
  Widget _buildStepCircle(int step, bool isActive) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? AppColors.primary : Colors.grey[300],
      ),
      child: Center(
        child: Text(
          step.toString(),
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
  Widget _buildDateSelection() {
    final selectedDate = ref.watch(rescheduleSelectedDateProvider);
    final doctorAsync = ref.watch(doctorByIdProvider(widget.appointment.doctorId));
    final now = DateTime.now();
    return doctorAsync.when(
      data: (doctor) {
        if (doctor == null) return const Center(child: Text('Doctor not found'));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select New Date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              DateFormat('MMMM yyyy').format(selectedDate),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('Mon', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                Text('Tue', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                Text('Wed', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                Text('Thu', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                Text('Fri', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                Text('Sat', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                Text('Sun', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 1,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: 42, // 6 weeks
                itemBuilder: (context, index) {
                  final firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
                  final dayOffset = firstDayOfMonth.weekday - 1; // Monday is 1
                  final day = index - dayOffset + 1;
                  if (day < 1 || day > DateTime(selectedDate.year, selectedDate.month + 1, 0).day) {
                    return Container(); // Empty cell
                  }
                  final date = DateTime(selectedDate.year, selectedDate.month, day);
                  final isSelected = selectedDate.year == date.year &&
                      selectedDate.month == date.month &&
                      selectedDate.day == date.day;
                  final isPast = date.isBefore(DateTime(now.year, now.month, now.day)) ||
                      date.isAtSameMomentAs(DateTime(now.year, now.month, now.day)); // Include today as past
                  final weekday = date.weekday;
                  final isAvailable = doctor.workDays.any((wd) => wd.weekday == weekday && wd.slots.isNotEmpty);
                  return GestureDetector(
                    onTap: isPast || !isAvailable
                        ? null
                        : () {
                            ref.read(rescheduleSelectedDateProvider.notifier).state = date;
                            ref.read(rescheduleSelectedTimeSlotProvider.notifier).state = null;
                          },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.orange
                            : isPast || !isAvailable
                                ? Colors.grey[200]
                                : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? Colors.orange
                              : isPast || !isAvailable
                                  ? Colors.grey[300]!
                                  : Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          day.toString(),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isPast || !isAvailable
                                    ? Colors.grey[400]
                                    : Colors.black,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    final previousMonth = DateTime(selectedDate.year, selectedDate.month - 1, 1);
                    if (previousMonth.isAfter(DateTime.now())) {
                      ref.read(rescheduleSelectedDateProvider.notifier).state = previousMonth;
                    }
                  },
                  icon: Icon(Icons.chevron_left, color: Colors.grey[600]),
                ),
                IconButton(
                  onPressed: () {
                    final nextMonth = DateTime(selectedDate.year, selectedDate.month + 1, 1);
                    final maxDate = DateTime.now().add(const Duration(days: 30));
                    if (nextMonth.isBefore(maxDate)) {
                      ref.read(rescheduleSelectedDateProvider.notifier).state = nextMonth;
                    }
                  },
                  icon: Icon(Icons.chevron_right, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }
  Widget _buildTimeSelection(Doctor doctor) {
    final selectedDate = ref.watch(rescheduleSelectedDateProvider);
    final selectedTimeSlot = ref.watch(rescheduleSelectedTimeSlotProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Time for ${_formatDate(selectedDate)}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: _buildTimeSlots(doctor.id, selectedDate, selectedTimeSlot),
          ),
        ),
      ],
    );
  }
  Widget _buildTimeSlots(String doctorId, DateTime selectedDate, String? selectedSlot) {
    final validationService = ref.read(validationServiceProvider);
    final slots = <String>[];
    for (int hour = 9; hour < 17; hour++) {
      for (int minute = 0; minute < 60; minute += 30) {
        slots.add('${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}');
      }
    }
    final availableSlots = slots.where((slot) {
      final timeParts = slot.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final slotDateTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        hour,
        minute,
      );
      return validationService.isTimeSlotAvailable(
        doctorId: doctorId,
        startTime: slotDateTime,
        excludeAppointmentId: widget.appointment.id, // Exclude current appointment
      );
    }).toList();
    if (availableSlots.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule_outlined, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No available time slots for this date',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: availableSlots.map((slot) {
        final isSelected = slot == selectedSlot;
        return GestureDetector(
          onTap: () {
            ref.read(rescheduleSelectedTimeSlotProvider.notifier).state = slot;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.orange : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? Colors.orange : Colors.grey[300]!,
                width: 1,
              ),
            ),
            child: Text(
              _formatTimeSlot(slot),
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
  void _handleNextButton() {
    if (_currentStep == 0) {
      setState(() {
        _currentStep = 1;
        _errorMessage = null;
      });
    } else {
      final selectedTimeSlot = ref.read(rescheduleSelectedTimeSlotProvider);
      if (selectedTimeSlot == null) {
        setState(() {
          _errorMessage = 'Please select a time slot';
        });
        return;
      }
      _rescheduleAppointment();
    }
  }
  String _formatDate(DateTime date) {
    return DateFormat('EEEE, MMM d, yyyy').format(date);
  }
  String _formatTime(DateTime time) {
    return DateFormat('h:mm a').format(time);
  }
  String _formatTimeSlot(String slot) {
    final parts = slot.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
