import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/data/models/doctor.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
import 'package:patient_appointment_app/data/services/validation_service.dart';
import 'package:patient_appointment_app/features/appointments/widgets/confirm_booking_dialog.dart';
final selectedDateProvider = StateProvider.autoDispose<DateTime>((ref) => DateTime.now());
final selectedTimeSlotProvider = StateProvider.autoDispose<String?>((ref) => null);
class SelectDateTimeScreen extends ConsumerStatefulWidget {
  final String doctorId;
  const SelectDateTimeScreen({super.key, required this.doctorId});
  @override
  ConsumerState<SelectDateTimeScreen> createState() => _SelectDateTimeScreenState();
}
class _SelectDateTimeScreenState extends ConsumerState<SelectDateTimeScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;
  final int _totalPages = 2;
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  void _goToNextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentPage++;
      });
    }
  }
  void _goToPreviousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentPage--;
      });
    } else {
      Navigator.pop(context);
    }
  }
  @override
  Widget build(BuildContext context) {
    final doctorAsync = ref.watch(doctorByIdProvider(widget.doctorId));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'Book Appointment',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: _goToPreviousPage,
        ),
      ),
      body: doctorAsync.when(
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
    );
  }
  Widget _buildContent(BuildContext context, Doctor doctor) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              _buildProgressIndicator(1, _currentPage >= 0),
              _buildProgressLine(_currentPage >= 1),
              _buildProgressIndicator(2, _currentPage >= 1),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                _currentPage == 0 ? 'Select Date' : 'Select Time',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildDateSelectionPage(doctor),
              _buildTimeSelectionPage(doctor),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _goToPreviousPage,
                child: const Text(
                  'Back',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: _currentPage == 0
                    ? _goToNextPage
                    : ref.watch(selectedTimeSlotProvider) != null
                        ? () => _showConfirmationDialog(context, doctor)
                        : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _currentPage == 0 ? 'Next' : 'Confirm',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildDateSelectionPage(Doctor doctor) {
    final selectedDate = ref.watch(selectedDateProvider);
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              Text('Mon', style: TextStyle(fontWeight: FontWeight.w500)),
              Text('Tue', style: TextStyle(fontWeight: FontWeight.w500)),
              Text('Wed', style: TextStyle(fontWeight: FontWeight.w500)),
              Text('Thu', style: TextStyle(fontWeight: FontWeight.w500)),
              Text('Fri', style: TextStyle(fontWeight: FontWeight.w500)),
              Text('Sat', style: TextStyle(fontWeight: FontWeight.w500)),
              Text('Sun', style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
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
                final isPast = date.isBefore(DateTime(now.year, now.month, now.day));
                final weekday = date.weekday;
                final isAvailable = doctor.workDays.any((wd) => wd.weekday == weekday);
                return GestureDetector(
                  onTap: isPast || !isAvailable
                      ? null
                      : () {
                          ref.read(selectedDateProvider.notifier).state = date;
                          ref.read(selectedTimeSlotProvider.notifier).state = null;
                        },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : isPast || !isAvailable
                              ? Colors.grey[200]
                              : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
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
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 16),
                Text(
                  'Selected Date: ${DateFormat('EEEE, MMM d, yyyy').format(selectedDate)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildTimeSelectionPage(Doctor doctor) {
    final selectedDate = ref.watch(selectedDateProvider);
    final selectedTimeSlot = ref.watch(selectedTimeSlotProvider);
    final validationService = ref.read(validationServiceProvider);
    final availableSlots = validationService.getAvailableTimeSlots(
      doctorId: widget.doctorId, 
      date: selectedDate
    );
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 16),
                Text(
                  DateFormat('EEEE, MMM d, yyyy').format(selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Morning',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildTimeSlots(
            availableSlots.where((slot) {
              final hour = int.parse(slot.split(':')[0]);
              return hour < 12;
            }).toList(),
            selectedTimeSlot,
          ),
          const SizedBox(height: 24),
          const Text(
            'Afternoon',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildTimeSlots(
            availableSlots.where((slot) {
              final hour = int.parse(slot.split(':')[0]);
              return hour >= 12 && hour < 17;
            }).toList(),
            selectedTimeSlot,
          ),
          const SizedBox(height: 24),
          const Text(
            'Evening',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildTimeSlots(
            availableSlots.where((slot) {
              final hour = int.parse(slot.split(':')[0]);
              return hour >= 17;
            }).toList(),
            selectedTimeSlot,
          ),
        ],
      ),
    );
  }
  Widget _buildTimeSlots(List<String> slots, String? selectedSlot) {
    if (slots.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          'No available slots',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: slots.map((slot) {
        final isSelected = slot == selectedSlot;
        return GestureDetector(
          onTap: () {
            ref.read(selectedTimeSlotProvider.notifier).state = slot;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? AppColors.primary : Colors.grey[300]!,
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
  String _formatTimeSlot(String slot) {
    final parts = slot.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
  void _showConfirmationDialog(BuildContext context, Doctor doctor) {
    final selectedDate = ref.read(selectedDateProvider);
    final selectedTimeSlot = ref.read(selectedTimeSlotProvider);
    if (selectedTimeSlot == null) return;
    final timeParts = selectedTimeSlot.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    final appointmentDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      hour,
      minute,
    );
    showDialog(
      context: context,
      builder: (context) => ConfirmBookingDialog(
        doctor: doctor,
        appointmentDateTime: appointmentDateTime,
        onConfirm: () {
          Navigator.pop(context); // Close dialog
          Navigator.pop(context); // Return to previous screen
        },
      ),
    );
  }
  Widget _buildProgressIndicator(int step, bool isActive) {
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
  Widget _buildProgressLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 2,
        color: isActive ? AppColors.primary : Colors.grey[300],
      ),
    );
  }
}
