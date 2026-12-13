import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:getitdone/state/app_state.dart';
class Pal {
  const Pal(this.bg, this.panel, this.ink, this.yellow, this.orange, this.mute);
  final Color bg, panel, ink, yellow, orange, mute;

  static const light = Pal(Color(0xFFF6E7CF), Color(0xFFFDF0DA), Color(0xFF141414), Color(0xFFFBD92F), Color(0xFFF47B2A), Color(0xFF6B5F4D));
  static const dark = Pal(Color(0xFF1B1812), Color(0xFF262219), Color(0xFFF6E7CF), Color(0xFFC9A91A), Color(0xFFF47B2A), Color(0xFFB3A68E));

  static Pal of(BuildContext c) {
    final s = Scope.of(c);
    final isDark = s.theme == 'dark' || (s.theme == 'system' && MediaQuery.platformBrightnessOf(c) == Brightness.dark);
    return isDark ? dark : light;
  }
}

const fixedInk = Color(0xFF141414); 