import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Notifications',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const <Widget>[
          Card(
            child: ListTile(
              leading: Icon(Icons.event_available),
              title: Text('Upcoming event'),
              subtitle: Text('Community Wellness starts tomorrow.'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.favorite_border),
              title: Text('Welcome'),
              subtitle: Text('Welcome to the SeniorSync community.'),
            ),
          ),
        ],
      ),
    );
  }
}
