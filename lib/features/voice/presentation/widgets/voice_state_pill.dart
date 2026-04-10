import 'package:flutter/material.dart';

import '../../domain/models/voice_enums.dart';

class VoiceStatePill extends StatelessWidget {
  const VoiceStatePill({super.key, required this.state});

  final VoiceUiState state;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      VoiceUiState.idle => ('Ready', const Color(0xFF1F7A6B)),
      VoiceUiState.listening => ('Listening', const Color(0xFF136F63)),
      VoiceUiState.processing => ('Processing', const Color(0xFF7B8E2D)),
      VoiceUiState.speaking => ('Responding', const Color(0xFF2E6AC7)),
      VoiceUiState.error => ('Needs attention', const Color(0xFFB3261E)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
