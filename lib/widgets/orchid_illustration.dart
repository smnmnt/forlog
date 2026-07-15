import 'package:flutter/material.dart';

import '../app/app_theme.dart';

class OrchidIllustration extends StatelessWidget {
  const OrchidIllustration({super.key, this.height = 230});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ColoredBox(
        color: AppColors.illustration,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned(
              right: -35,
              top: -45,
              child: _SoftCircle(size: 150, color: Color(0xFFCEDFC2)),
            ),
            const Positioned(
              left: -45,
              bottom: -65,
              child: _SoftCircle(size: 180, color: Color(0xFFEAF1E4)),
            ),
            Icon(
              Icons.local_florist_rounded,
              size: height * .57,
              color: AppColors.plant,
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
