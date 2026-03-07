import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

class AppFonts {
  static TextStyle photobooth = GoogleFonts.playfairDisplay(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: ColoursData.richBrown,
    letterSpacing: 6,
  );

  static TextStyle scanning = GoogleFonts.courierPrime(
    color: ColoursData.brightGold,
    fontSize: 16,
    fontWeight: FontWeight.bold,
    letterSpacing: 1,
  );

  static TextStyle badge = GoogleFonts.courierPrime(
    color: ColoursData.olive,
    fontSize: 11,
    letterSpacing: 1,
  );

  static TextStyle emotionsFirst = GoogleFonts.courierPrime(
    color: ColoursData.brightGold,
    fontSize: 17,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  static TextStyle emotionsRest = GoogleFonts.courierPrime(
    color: ColoursData.cream,
    fontSize: 13,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.5,
  );
}
