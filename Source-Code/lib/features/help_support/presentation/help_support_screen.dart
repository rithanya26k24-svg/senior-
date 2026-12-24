import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Help & Support',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const <Widget>[
          Card(
            child: ListTile(
              leading: Icon(Icons.question_answer),
              title: Text('Frequently asked questions'),
              subtitle: Text('Learn how SeniorSync works'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.support_agent),
              title: Text('Contact support'),
              subtitle: Text('Get help from the community team'),
            ),
          ),
        ],
      ),
    );
  }
}
