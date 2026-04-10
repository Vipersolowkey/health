import 'package:flutter/material.dart';

import '../../domain/models/voice_enums.dart';

class VoiceOrbButton extends StatelessWidget {
  const VoiceOrbButton({
    super.key,
    required this.state,
    required this.onTap,
    required this.isBusy,
  });

  final VoiceUiState state;
  final VoidCallback? onTap;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      VoiceUiState.listening => const Color(0xFF136F63),
      VoiceUiState.processing => const Color(0xFF7B8E2D),
      VoiceUiState.speaking => const Color(0xFF2E6AC7),
      VoiceUiState.error => const Color(0xFFB3261E),
      VoiceUiState.idle => Theme.of(context).colorScheme.primary,
    };

    final icon = switch (state) {
      VoiceUiState.listening => Icons.stop_rounded,
      VoiceUiState.processing => Icons.more_horiz_rounded,
      VoiceUiState.speaking => Icons.graphic_eq_rounded,
      VoiceUiState.error => Icons.refresh_rounded,
      VoiceUiState.idle => Icons.mic_rounded,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color, Color.alphaBlend(Colors.white.withOpacity(0.08), color)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.28),
            blurRadius: state == VoiceUiState.listening ? 34 : 22,
            spreadRadius: state == VoiceUiState.listening ? 6 : 0,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isBusy ? null : onTap,
          child: Center(
            child: Icon(icon, color: Colors.white, size: 40),
          ),
        ),
      ),
    );
  }
}
