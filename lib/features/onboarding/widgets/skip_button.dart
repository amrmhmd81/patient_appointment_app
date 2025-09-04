import 'package:flutter/material.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/core/constants/numbers.dart';
import 'package:patient_appointment_app/features/auth/signin_screen.dart';
class SkipButton extends StatelessWidget {
  final double screenWidth;
  const SkipButton({super.key, required this.screenWidth});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignInPhoneScreen())),
      child: Container(
        width: screenWidth / 3,
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppNumbers.buttonRadius),
          border: Border.all(color: AppColors.primary)
        ),
        child: const Center(child: Text('Skip', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),)),
      ),
    );
  }
}
