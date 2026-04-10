import '../../../domain/models/conversation_message.dart';
import '../../../domain/models/voice_enums.dart';

class ConversationStageSnapshot {
  const ConversationStageSnapshot({
    required this.stage,
    required this.nextQuestionHint,
    required this.summary,
  });

  final String stage;
  final String nextQuestionHint;
  final String summary;
}

class ConversationStagePlanner {
  static ConversationStageSnapshot analyze({
    required SessionMode mode,
    required String userText,
    required List<ConversationMessage> history,
  }) {
    final combined = [...history.map((item) => item.content), userText].join(' ').toLowerCase();
    return switch (mode) {
      SessionMode.stressSupport => _stress(combined),
      SessionMode.foodSymptomCheck => _food(combined),
      SessionMode.calming => _calming(combined),
    };
  }

  static ConversationStageSnapshot _stress(String text) {
    final hasSleep = _containsAny(text, ['sleep', 'insomnia', 'hours a night', '4 to 5 hours', '4-5 hours']);
    final hasTrigger = _containsAny(text, ['work', 'study', 'family', 'finance', 'deadline', 'pressure']);
    final hasDuration = _containsAny(text, ['days', 'weeks', 'months', 'for a while', 'lately']);
    final hasImpact = _containsAny(text, ['focus', 'daily routine', 'concentration', 'patience', 'energy during the day', 'performance']);
    final hasMood = _containsAny(text, ['overwhelmed', 'drained', 'low', 'irritable', 'burnout', 'anxious', 'overthinking']);

    if (!hasMood) {
      return const ConversationStageSnapshot(
        stage: 'stress_signal_check',
        nextQuestionHint: 'Ask what stress, mood, or energy signal feels strongest right now.',
        summary: 'Still collecting the main emotional or stress-related signal.',
      );
    }
    if (!hasSleep) {
      return const ConversationStageSnapshot(
        stage: 'stress_sleep',
        nextQuestionHint: 'Ask about sleep quality or how many hours they are sleeping.',
        summary: 'Stress signals are present, but sleep context is still missing.',
      );
    }
    if (!hasTrigger) {
      return const ConversationStageSnapshot(
        stage: 'stress_trigger',
        nextQuestionHint: 'Ask what is driving the pressure most right now.',
        summary: 'Sleep or emotional strain is known, but the main trigger is still unclear.',
      );
    }
    if (!hasDuration) {
      return const ConversationStageSnapshot(
        stage: 'stress_duration',
        nextQuestionHint: 'Ask how long this has been going on.',
        summary: 'Core stress signals are known, but duration is still missing.',
      );
    }
    if (!hasImpact) {
      return const ConversationStageSnapshot(
        stage: 'stress_impact',
        nextQuestionHint: 'Ask how much this is affecting focus, work, study, or daily life.',
        summary: 'Stress pattern is clear, but daily impact still needs to be measured.',
      );
    }
    return const ConversationStageSnapshot(
      stage: 'stress_reflect',
      nextQuestionHint: 'Reflect the pattern and ask one focused follow-up about the strongest remaining stress point.',
      summary: 'Enough stress context exists to reflect the pattern and refine one detail at a time.',
    );
  }

  static ConversationStageSnapshot _food(String text) {
    final hasSymptoms = _containsAny(text, ['stomach', 'nausea', 'bloating', 'diarrhea', 'vomiting', 'headache', 'dizzy', 'dizziness']);
    final hasTiming = _containsAny(text, ['today', 'after', 'morning', 'night', 'hours ago', 'started']);
    final hasSeverity = _containsAny(text, ['mild', 'moderate', 'severe', 'pain', 'tight', 'hurts']);
    final hasFood = _containsAny(text, ['ate', 'drink', 'coffee', 'tea', 'food', 'spicy', 'fried', 'oily', 'meal']);
    final hasRelatedSymptoms = _containsAny(text, ['vomiting', 'diarrhea', 'fever', 'bloating', 'palpitations']);
    final asksFoodHealth = _containsAny(text, ['healthy', 'good for health', 'is this good', 'is it healthy', 'tot cho suc khoe']);
    final asksWeightLoss = _containsAny(text, ['weight loss', 'lose weight', 'fat loss', 'diet plan', 'calorie deficit', 'slim down']);

    if (asksWeightLoss) {
      return const ConversationStageSnapshot(
        stage: 'food_weight_goal',
        nextQuestionHint: 'Offer a realistic weight-loss starter plan and ask one short question about routine or meals only if needed.',
        summary: 'The user wants food guidance connected to weight loss.',
      );
    }
    if (asksFoodHealth && !hasFood) {
      return const ConversationStageSnapshot(
        stage: 'food_health_review',
        nextQuestionHint: 'Ask what they ate so you can review how balanced or processed it sounds.',
        summary: 'The user wants to know whether their food choice sounds supportive of health.',
      );
    }
    if (!hasSymptoms && asksFoodHealth) {
      return const ConversationStageSnapshot(
        stage: 'food_health_review',
        nextQuestionHint: 'Break down whether the meal sounds balanced, sugary, fried, salty, or protein-poor in a practical way.',
        summary: 'Food quality review is the main need rather than symptom screening.',
      );
    }
    if (!hasSymptoms) {
      return const ConversationStageSnapshot(
        stage: 'food_symptom_signal',
        nextQuestionHint: 'Ask what symptom feels most noticeable right now.',
        summary: 'Still collecting the main symptom pattern.',
      );
    }
    if (!hasTiming) {
      return const ConversationStageSnapshot(
        stage: 'food_timing',
        nextQuestionHint: 'Ask when the symptoms started and whether they began soon after eating or drinking.',
        summary: 'Symptoms are known, but timing is still missing.',
      );
    }
    if (!hasSeverity) {
      return const ConversationStageSnapshot(
        stage: 'food_severity',
        nextQuestionHint: 'Ask how strong the symptom feels right now.',
        summary: 'Timing is known, but severity is still unclear.',
      );
    }
    if (!hasFood) {
      return const ConversationStageSnapshot(
        stage: 'food_exposure',
        nextQuestionHint: 'Ask what food or drink came before the symptoms.',
        summary: 'The symptom pattern is forming, but food exposure is missing.',
      );
    }
    if (!hasRelatedSymptoms) {
      return const ConversationStageSnapshot(
        stage: 'food_related_symptoms',
        nextQuestionHint: 'Ask whether there is vomiting, diarrhea, fever, or another linked symptom.',
        summary: 'Timing, severity, and food exposure are known, but related symptoms still need checking.',
      );
    }
    return const ConversationStageSnapshot(
      stage: 'food_reflect',
      nextQuestionHint: 'Reflect the likely contributor and ask one missing detail only.',
      summary: 'Enough food and symptom context exists to refine the likely pattern carefully.',
    );
  }

  static ConversationStageSnapshot _calming(String text) {
    final hasBreathing = _containsAny(text, ['breathe', 'breathing', 'inhale', 'exhale']);
    final hasBody = _containsAny(text, ['chest', 'shoulders', 'jaw', 'body', 'stomach', 'tension']);
    final hasMind = _containsAny(text, ['racing thoughts', 'panic', 'overwhelmed', 'mind', 'restless']);

    if (!hasMind && !hasBody) {
      return const ConversationStageSnapshot(
        stage: 'calming_signal',
        nextQuestionHint: 'Ask what feels strongest right now: body tension, racing thoughts, or emotional heaviness.',
        summary: 'Still identifying the main calming need.',
      );
    }
    if (!hasBreathing) {
      return const ConversationStageSnapshot(
        stage: 'calming_breath',
        nextQuestionHint: 'Offer one short breathing reset.',
        summary: 'A calming entry point is clear, but no breathing step has been offered yet.',
      );
    }
    if (!hasBody) {
      return const ConversationStageSnapshot(
        stage: 'calming_body',
        nextQuestionHint: 'Ask where the tension is felt in the body.',
        summary: 'Breathing is underway, but body-location awareness is still missing.',
      );
    }
    return const ConversationStageSnapshot(
      stage: 'calming_reflect',
      nextQuestionHint: 'Gently check what changed after the calming step.',
      summary: 'Enough calming context exists to reflect and guide the next soothing step.',
    );
  }

  static bool _containsAny(String text, List<String> needles) {
    for (final needle in needles) {
      if (text.contains(needle)) {
        return true;
      }
    }
    return false;
  }
}