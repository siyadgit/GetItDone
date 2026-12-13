
import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/models/task.dart';
import 'package:google_fonts/google_fonts.dart';

TextStyle mono(Color c, {double size = 14, FontWeight weight = FontWeight.w400}) =>
    GoogleFonts.spaceMono(color: c, fontSize: size, fontWeight: weight);

TextStyle head(Color c, {double size = 16}) =>
    GoogleFonts.spaceGrotesk(color: c, fontSize: size, fontWeight: FontWeight.w700);

String fmtDate(DateTime? d) {
  if (d == null) return 'No date';
  final n = DateTime.now();
  if (d.year == n.year && d.month == n.month && d.day == n.day) return 'Today';
  return '${months[d.month - 1]} ${d.day}';
}

InputDecoration deco(Pal p, {String? hint}) {
  OutlineInputBorder b(Color c, double w) =>
      OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    hintText: hint,
    hintStyle: mono(p.mute),
    isDense: true,
    filled: true,
    fillColor: p.panel,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: b(p.ink, 2),
    enabledBorder: b(p.ink, 2),
    focusedBorder: b(p.orange, 3),
  );
}