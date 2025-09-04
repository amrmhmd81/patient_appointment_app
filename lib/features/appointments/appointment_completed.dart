import 'package:flutter/material.dart';

class AppointmentCompleted extends StatelessWidget {
  const AppointmentCompleted({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointment Completed'),
      ),
      body: const Center(
        child: Text('No completed appointments.'),
      ),
    );
  }
}
