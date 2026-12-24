import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/primary_button.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Attendance',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Card(
              child: ListTile(
                leading: Icon(Icons.fact_check),
                title: Text('Today'),
                subtitle: Text('Community Wellness'),
              ),
            ),
            const Spacer(),
            PrimaryButton(
              label: 'Check in',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Attendance ready to record')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
