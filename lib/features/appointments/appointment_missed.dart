import 'package:flutter/material.dart';

class AppointmentMissed extends StatelessWidget {
  const AppointmentMissed({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointment Missed'),
      ),
      body: const Center(
        child: Text('No missed appointments.'),
      ),
    );
  }
}
