import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

 

class MicButton extends StatelessWidget {
  final double size;
  final bool isRecording;

  const MicButton({
    super.key,
    required this.size,
    this.isRecording = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isRecording
              ? [
                  AppColors.secondary,
                  AppColors.secondaryDark,
                ]
              : [
                  AppColors.primary,
                  AppColors.primaryDark,
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: (isRecording ? AppColors.secondary : AppColors.primary)
                .withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            isRecording ? Icons.stop : Icons.mic,
            key: ValueKey(isRecording),
            size: size * 0.4,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}