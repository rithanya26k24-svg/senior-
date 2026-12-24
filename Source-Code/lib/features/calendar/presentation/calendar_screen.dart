import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();

    return AppScaffold(
      title: 'Calendar',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: <Widget>[
                  Text(
                    '${today.year}-${today.month.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  const Icon(Icons.calendar_today, size: 64),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.event_available),
              title: Text('Upcoming schedule'),
              subtitle: Text('No urgent items today'),
            ),
          ),
        ],
      ),
    );
  }
}
