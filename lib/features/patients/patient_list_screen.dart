import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/data/models/patient.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
import 'package:patient_appointment_app/features/patients/patient_profile_screen.dart';
final selectedGenderProvider = StateProvider<String>((ref) => '');
final selectedAgeRangeProvider = StateProvider<String>((ref) => '');
final patientsProvider = FutureProvider<List<Patient>>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return hiveService.getPatients();
});
final filteredPatientsProvider = Provider<List<Patient>>((ref) {
  final patientsAsyncValue = ref.watch(patientsProvider);
  final selectedGender = ref.watch(selectedGenderProvider);
  final selectedAgeRange = ref.watch(selectedAgeRangeProvider);
  return patientsAsyncValue.when(
    data: (patients) {
      var filtered = List<Patient>.from(patients);
      if (selectedGender.isNotEmpty) {
        filtered = filtered.where((p) => p.gender == selectedGender).toList();
      }
      if (selectedAgeRange.isNotEmpty) {
        filtered = filtered.where((p) {
          final age = p.age;
          switch (selectedAgeRange) {
            case '0-10': return age >= 0 && age <= 10;
            case '10-20': return age > 10 && age <= 20;
            case '20-30': return age > 20 && age <= 30;
            case '30-40': return age > 30 && age <= 40;
            case '40-50': return age > 40 && age <= 50;
            case '50-60': return age > 50 && age <= 60;
            case '60-70': return age > 60 && age <= 70;
            case 'Above 70': return age > 70;
            default: return true;
          }
        }).toList();
      }
      return filtered;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
class PatientListScreen extends ConsumerStatefulWidget {
  const PatientListScreen({super.key});
  @override
  ConsumerState<PatientListScreen> createState() => _PatientListScreenState();
}
class _PatientListScreenState extends ConsumerState<PatientListScreen> {
  Widget _buildFilterDialog(ScrollController scrollController) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          controller: scrollController,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Gender',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Consumer(
                  builder: (context, ref, child) {
                    final selectedGender = ref.watch(selectedGenderProvider);
                    return Row(
                      children: [
                        _buildFilterChip(
                          label: 'Male',
                          selected: selectedGender == 'Male',
                          onSelected: (selected) {
                            ref.read(selectedGenderProvider.notifier).state = selected ? 'Male' : '';
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          label: 'Female',
                          selected: selectedGender == 'Female',
                          onSelected: (selected) {
                            ref.read(selectedGenderProvider.notifier).state = selected ? 'Female' : '';
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          label: 'Others',
                          selected: selectedGender == 'Others',
                          onSelected: (selected) {
                            ref.read(selectedGenderProvider.notifier).state = selected ? 'Others' : '';
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Age Range',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Consumer(
                  builder: (context, ref, child) {
                    final selectedAgeRange = ref.watch(selectedAgeRangeProvider);
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildFilterChip(
                          label: '0-10',
                          selected: selectedAgeRange == '0-10',
                          onSelected: (selected) {
                            ref.read(selectedAgeRangeProvider.notifier).state = selected ? '0-10' : '';
                          },
                        ),
                        _buildFilterChip(
                          label: '10-20',
                          selected: selectedAgeRange == '10-20',
                          onSelected: (selected) {
                            ref.read(selectedAgeRangeProvider.notifier).state = selected ? '10-20' : '';
                          },
                        ),
                        _buildFilterChip(
                          label: '20-30',
                          selected: selectedAgeRange == '20-30',
                          onSelected: (selected) {
                            ref.read(selectedAgeRangeProvider.notifier).state = selected ? '20-30' : '';
                          },
                        ),
                        _buildFilterChip(
                          label: '30-40',
                          selected: selectedAgeRange == '30-40',
                          onSelected: (selected) {
                            ref.read(selectedAgeRangeProvider.notifier).state = selected ? '30-40' : '';
                          },
                        ),
                        _buildFilterChip(
                          label: '40-50',
                          selected: selectedAgeRange == '40-50',
                          onSelected: (selected) {
                            ref.read(selectedAgeRangeProvider.notifier).state = selected ? '40-50' : '';
                          },
                        ),
                        _buildFilterChip(
                          label: '50-60',
                          selected: selectedAgeRange == '50-60',
                          onSelected: (selected) {
                            ref.read(selectedAgeRangeProvider.notifier).state = selected ? '50-60' : '';
                          },
                        ),
                        _buildFilterChip(
                          label: '60-70',
                          selected: selectedAgeRange == '60-70',
                          onSelected: (selected) {
                            ref.read(selectedAgeRangeProvider.notifier).state = selected ? '60-70' : '';
                          },
                        ),
                        _buildFilterChip(
                          label: 'Above 70',
                          selected: selectedAgeRange == 'Above 70',
                          onSelected: (selected) {
                            ref.read(selectedAgeRangeProvider.notifier).state = selected ? 'Above 70' : '';
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(selectedGenderProvider.notifier).state = '';
                      ref.read(selectedAgeRangeProvider.notifier).state = '';
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Close'),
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
  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required Function(bool) onSelected,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSelected(!selected),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : Colors.grey[300]!,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'Patient List',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) => DraggableScrollableSheet(
                  initialChildSize: 0.7,
                  minChildSize: 0.5,
                  maxChildSize: 0.95,
                  expand: false,
                  builder: (context, scrollController) => _buildFilterDialog(scrollController),
                ),
              );
            },
            icon: const Icon(
              Icons.filter_alt_outlined,
              color: Colors.white,
            ),
          ),
          IconButton(
            onPressed: () {
              showSearch(
                context: context,
                delegate: PatientSearchDelegate(ref),
              );
            },
            icon: const Icon(
              Icons.search,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final filteredPatients = ref.watch(filteredPatientsProvider);
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: filteredPatients.length,
            itemBuilder: (context, index) {
              final patient = filteredPatients[index];
              return _buildPatientItem(patient);
            },
          );
        },
      ),
    );
  }
  Widget _buildPatientItem(Patient patient) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          backgroundImage: patient.avatarUrl != null ? NetworkImage(patient.avatarUrl!) : null,
          child: patient.avatarUrl == null
              ? const Icon(
                  Icons.person,
                  color: AppColors.primary,
                  size: 25,
                )
              : null,
        ),
        title: Text(
          patient.name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${patient.age} years',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        trailing: IconButton(
          icon: Icon(
            Icons.more_vert,
            color: Colors.grey[600],
          ),
          onPressed: () {
            showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (context) => _buildPatientOptions(patient),
            );
          },
        ),
      ),
    );
  }
  Widget _buildPatientOptions(Patient patient) {
    return Container(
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
          Text(
            patient.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.calendar_today, color: AppColors.primary),
            title: const Text('View Appointments'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PatientProfileScreen(patient: patient),
                ),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.edit, color: Colors.blue[400]),
            title: const Text('Edit Details'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.delete, color: Colors.red[400]),
            title: const Text('Delete Patient'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
class PatientSearchDelegate extends SearchDelegate {
  final WidgetRef ref;
  PatientSearchDelegate(this.ref);
  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          color: Colors.white,
          fontSize: 18,
        ),
      ),
    );
  }
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }
  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }
  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }
  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }
  Widget _buildSearchResults() {
    final patientsAsyncValue = ref.watch(patientsProvider);
    if (query.isEmpty) return const SizedBox();
    return patientsAsyncValue.when(
      data: (patients) {
        final filteredPatients = patients.where((patient) {
          return patient.name.toLowerCase().contains(query.toLowerCase());
        }).toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        if (filteredPatients.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No patients found',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Try a different search term',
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
        return ListView.builder(
          itemCount: filteredPatients.length,
          itemBuilder: (context, index) {
            final patient = filteredPatients[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: const Icon(
                  Icons.person,
                  color: AppColors.primary,
                ),
              ),
              title: Text(patient.name),
              subtitle: Text('${patient.age} years'),
              onTap: () {
                close(context, patient);
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Text('Error loading patients: ${error.toString()}'),
      ),
    );
  }
}
