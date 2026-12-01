import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextStyle display({Color? color, FontWeight weight = FontWeight.w800}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 32,
      fontWeight: weight,
      color: color,
      letterSpacing: -0.5,
    );
  }

  static TextStyle headingLarge({Color? color, FontWeight weight = FontWeight.w700}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 24,
      fontWeight: weight,
      color: color,
      letterSpacing: -0.3,
    );
  }

  static TextStyle headingMedium({Color? color, FontWeight weight = FontWeight.w600}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 18,
      fontWeight: weight,
      color: color,
    );
  }

  static TextStyle bodyLarge({Color? color, FontWeight weight = FontWeight.w400}) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: weight,
      color: color,
      height: 1.5,
    );
  }

  static TextStyle bodyMedium({Color? color, FontWeight weight = FontWeight.w400}) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: weight,
      color: color,
      height: 1.4,
    );
  }

  static TextStyle caption({Color? color, FontWeight weight = FontWeight.w500}) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: weight,
      color: color,
      letterSpacing: 0.2,
    );
  }

  static TextStyle badge({Color? color, FontWeight weight = FontWeight.w700}) {
    return GoogleFonts.inter(
      fontSize: 11,
      fontWeight: weight,
      color: color,
      letterSpacing: 0.5,
    );
  }
}

