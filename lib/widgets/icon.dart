import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Iconoir icon from assets/icons/`name`.svg, tinted.
class KIcon extends StatelessWidget {
  const KIcon(this.name, {super.key, this.size = 18, this.color = const Color(0xFF16203B)});
  final String name;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => SvgPicture.asset('assets/icons/$name.svg',
      width: size, height: size, colorFilter: ColorFilter.mode(color, BlendMode.srcIn));
}
