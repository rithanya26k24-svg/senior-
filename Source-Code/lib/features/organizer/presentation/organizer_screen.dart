import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';

class OrganizerScreen extends StatelessWidget {
  const OrganizerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Organizer',
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'Add organizer item',
        child: const Icon(Icons.add),
      ),
      body: const Center(
        child: Text('Manage community events and participants'),
      ),
    );
  }
}
