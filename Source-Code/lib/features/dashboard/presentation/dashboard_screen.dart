import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_scaffold.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<_DashboardItem> items = <_DashboardItem>[
      _DashboardItem('Events', Icons.event, AppRoutes.events),
      _DashboardItem('Calendar', Icons.calendar_month, AppRoutes.calendar),
      _DashboardItem('Attendance', Icons.fact_check, AppRoutes.attendance),
      _DashboardItem(
          'Notifications', Icons.notifications, AppRoutes.notifications),
      _DashboardItem('Organizer', Icons.manage_accounts, AppRoutes.organizer),
      _DashboardItem('Profile', Icons.person, AppRoutes.profile),
      _DashboardItem('Settings', Icons.settings, AppRoutes.settings),
      _DashboardItem('Help & support', Icons.help, AppRoutes.helpSupport),
    ];

    return AppScaffold(
      title: 'SeniorSync',
      actions: <Widget>[
        IconButton(
          tooltip: 'Notifications',
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.notifications),
          icon: const Icon(Icons.notifications_outlined),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Good day!',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                SizedBox(height: 8),
                Text('Here is what is happening in your community.'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
            ),
            itemBuilder: (BuildContext context, int index) {
              final _DashboardItem item = items[index];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.pushNamed(context, item.route),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(item.icon, size: 32),
                        const SizedBox(height: 8),
                        Text(item.label),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DashboardItem {
  const _DashboardItem(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}
