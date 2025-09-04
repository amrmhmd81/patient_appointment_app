import 'package:flutter/material.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/core/constants/numbers.dart';
class NextButton extends StatelessWidget {
  final double screenWidth;
  final Widget nextPage;
  const NextButton({
    super.key,
    required this.screenWidth,
    required this.nextPage,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => nextPage),
      ),
      child: Container(
        width: screenWidth / 3,
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppNumbers.buttonRadius),
        ),
        child: const Center(
          child: Text(
            'Next',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
