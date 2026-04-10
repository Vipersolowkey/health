import 'package:flutter/material.dart';

import '../../domain/models/voice_enums.dart';

class TranscriptBubble extends StatelessWidget {
  const TranscriptBubble({
    super.key,
    required this.role,
    required this.content,
  });

  final ConversationRole role;
  final String content;

  @override
  Widget build(BuildContext context) {
    final isUser = role == ConversationRole.user;
    final color = isUser ? Theme.of(context).colorScheme.primary : Colors.white;
    final textColor = isUser ? Colors.white : Theme.of(context).colorScheme.onSurface;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(22),
              topRight: const Radius.circular(22),
              bottomLeft: Radius.circular(isUser ? 22 : 8),
              bottomRight: Radius.circular(isUser ? 8 : 22),
            ),
            border: isUser ? null : Border.all(color: const Color(0xFFDDEAE5)),
          ),
          child: Text(
            content,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textColor),
          ),
        ),
      ),
    );
  }
}
