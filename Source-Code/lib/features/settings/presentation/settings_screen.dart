import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _largeText = false;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Settings',
      body: ListView(
        children: <Widget>[
          SwitchListTile(
            title: const Text('Notifications'),
            value: _notifications,
            onChanged: (bool value) {
              setState(() {
                _notifications = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Large text'),
            value: _largeText,
            onChanged: (bool value) {
              setState(() {
                _largeText = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
