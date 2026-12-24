import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum AppStatusType {
  success,
  error,
  warning,
}

class AppStatusMessage extends StatelessWidget {
  const AppStatusMessage({
    required this.message,
    required this.type,
    super.key,
  });

  final String message;
  final AppStatusType type;

  @override
  Widget build(BuildContext context) {
    late final Color background;
    late final Color foreground;
    late final IconData icon;

    switch (type) {
      case AppStatusType.success:
        background = AppColors.successSurface;
        foreground = AppColors.success;
        icon = Icons.check_circle_outline;
      case AppStatusType.error:
        background = AppColors.errorSurface;
        foreground = AppColors.error;
        icon = Icons.error_outline;
      case AppStatusType.warning:
        background = AppColors.warningSurface;
        foreground = AppColors.warning;
        icon = Icons.warning_amber_outlined;
    }

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: foreground, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: foreground, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
