import 'package:flutter/material.dart';
import 'package:patient_appointment_app/core/constants/colors.dart';
import 'package:patient_appointment_app/features/onboarding/onboarding2.dart';
import 'package:patient_appointment_app/features/onboarding/widgets/next_button.dart';
import 'package:patient_appointment_app/features/onboarding/widgets/skip_button.dart';
class Onboarding1Screen extends StatelessWidget {
  const Onboarding1Screen({super.key});
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Transform.translate(
            offset: const Offset(0, 0),
            child: Expanded(
              child: Image.asset('assets/images/onboarding1/onboarding1.png'),
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Never miss an appointment!',
                      style: TextStyle(fontSize: 22),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'App will let you know about all upcoming appointments on time',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(60),
                      child: Image.asset(
                        'assets/images/onboarding1/point1.png',
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SkipButton(screenWidth: size.width),
                        NextButton(
                          screenWidth: size.width,
                          nextPage: const Onboarding2Screen(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
