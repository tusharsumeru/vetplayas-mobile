import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Paw-print logo in a rounded square (e.g. for splash and login).
class PawLogo extends StatelessWidget {
  const PawLogo({
    super.key,
    this.size = 48,
    this.iconColor = Colors.white,
    this.backgroundColor = const Color(0xFF3B6FF5),
  });

  final double size;
  final Color iconColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        'assets/icons/paw.svg',
        width: size * 0.5,
        height: size * 0.5,
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      ),
    );
  }
}
