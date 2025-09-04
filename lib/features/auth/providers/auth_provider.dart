import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
import 'package:patient_appointment_app/features/settings/providers/settings_provider.dart';
class AuthState {
  final String phoneNumber;
  final String otp;
  final bool isLoading;
  final bool isAuthenticated;
  final String? error;
  const AuthState({
    this.phoneNumber = '',
    this.otp = '',
    this.isLoading = false,
    this.isAuthenticated = false,
    this.error,
  });
  AuthState copyWith({
    String? phoneNumber,
    String? otp,
    bool? isLoading,
    bool? isAuthenticated,
    String? error,
  }) {
    return AuthState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otp: otp ?? this.otp,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      error: error,
    );
  }
}
class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  AuthNotifier(this.ref) : super(const AuthState()) {
    _checkAuthStatus();
  }
  Future<void> _checkAuthStatus() async {
    final hiveService = ref.read(hiveServiceProvider);
    final isAuth = hiveService.isLoggedIn;
    state = state.copyWith(isAuthenticated: isAuth);
  }
  void setPhoneNumber(String phone) {
    state = state.copyWith(phoneNumber: phone, error: null);
  }
  void setOtp(String otp) {
    state = state.copyWith(otp: otp, error: null);
  }
  bool isValidEgyptianPhone(String phone) {
    String cleanPhone = phone.replaceAll(RegExp(r'[+\s]'), '');
    if (cleanPhone.startsWith('20') && cleanPhone.length == 12) {
      String actualNumber = cleanPhone.substring(2);
      if (actualNumber.startsWith('0')) {
        return false;
      }
      List<String> validPrefixes = ['10', '11', '12', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57', '58', '59', '60', '61', '62', '63', '64', '65', '66', '67', '68', '69', '70', '71', '72', '73', '74', '75', '76', '77', '78', '79', '80', '81', '82', '83', '84', '85', '86', '87', '88', '89', '90', '91', '92', '93', '94', '95', '96', '97', '98', '99'];
      return validPrefixes.contains(actualNumber.substring(0, 2));
    }
    return false;
  }
  Future<void> sendOtp() async {
    if (!isValidEgyptianPhone(state.phoneNumber)) {
      state = state.copyWith(
        error: 'Please enter a valid Egyptian phone number',
        isLoading: false,
      );
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(seconds: 2));
    state = state.copyWith(isLoading: false);
  }
  Future<void> verifyOtp() async {
    if (state.otp.length != 6) {
      state = state.copyWith(
        error: 'Please enter a valid 6-digit OTP',
        isLoading: false,
      );
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(seconds: 2));
    await ref.read(settingsProvider.notifier).setLoggedIn(true, phoneNumber: state.phoneNumber);
    state = state.copyWith(
      isLoading: false,
      isAuthenticated: true,
    );
  }
  Future<void> signOut() async {
    await ref.read(settingsProvider.notifier).logout();
    state = state.copyWith(
      isAuthenticated: false,
      phoneNumber: '',
      otp: '',
    );
  }
}
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
