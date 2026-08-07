import 'package:aero_messenger/app/theme/aero_theme.dart';
import 'package:flutter/material.dart';

enum PresenceStatus {
  connected,
  away,
  busy,
  offline;

  static PresenceStatus fromValue(String? value) =>
      values.where((item) => item.name == value).firstOrNull ?? offline;
  Color get color => switch (this) {
        connected => AeroColors.green,
        away => AeroColors.orange,
        busy => AeroColors.red,
        offline => Colors.grey
      };
}
