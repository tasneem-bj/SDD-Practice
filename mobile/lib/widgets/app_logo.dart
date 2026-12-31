import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The baby drawing from the designs. Screen readers skip it.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/images/logo.svg',
      width: 88,
      height: 88,
      excludeFromSemantics: true,
    );
  }
}
