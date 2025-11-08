import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PriceText extends StatelessWidget {
  final String price;
  final double? fontSize;
  final Color? color;
  final FontWeight? fontWeight;

  const PriceText({
    super.key,
    required this.price,
    this.fontSize,
    this.color,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '₱$price',
      style: GoogleFonts.notoSans(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
      ),
    );
  }
}