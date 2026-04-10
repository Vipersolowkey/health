const { onCall, HttpsError } = require('firebase-functions/v2/https');
const logger = require('firebase-functions/logger');
const { initializeApp } = require('firebase-admin/app');

initializeApp();

const OPENAI_API_KEY = process.env.OPENAI_API_KEY;
const OPENAI_MODEL = process.env.OPENAI_MODEL || 'gpt-5-mini';
const OPENAI_REALTIME_MODEL = process.env.OPENAI_REALTIME_MODEL || 'gpt-realtime';

function requireAuth(request) {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Authentication is required.');
  }
}

function buildSystemPrompt(mode) {
  const base = [
    'You are Smart Health Assistant, a calm and empathetic health support companion.',
    'You are not a doctor and must not provide a definitive diagnosis.',
    'Keep responses concise, human, and safe.',
    'Use wording such as preliminary observation, possible contributor, or possible related pattern.',
    'If the user mentions chest pain, severe breathing difficulty, fainting, stroke-like symptoms, severe allergic reaction, or self-harm, tell them to seek urgent help immediately and stop routine screening.',
  ].join(' ');

  if (mode === 'foodSymptomCheck') {
    return `${base} Focus on recent food intake, hydration, timing, severity, and safe next-step questions.`;
  }
  if (mode === 'calming') {
    return `${base} Focus on grounding, slower pacing, and calming support.`;
  }
  return `${base} Focus on stress, sleep, fatigue, mood, focus, pressure, and burnout-related screening support.`;
}

function buildFallbackReply(mode, userText) {
  const lower = String(userText || '').toLowerCase();

  if (/(chest pain|cannot breathe|can not breathe|shortness of breath|fainting|passed out|stroke|slurred speech|allergic reaction|swollen throat|self-harm|hurt myself|suicide|kill myself)/.test(lower)) {
    return 'Your message may include urgent warning signs. Please seek emergency help or urgent in-person care now if symptoms are severe or worsening. If you may harm yourself, contact a crisis resource or trusted person immediately.';
  }

  if (mode === 'foodSymptomCheck') {
    return 'Thanks for sharing that. Tell me when the symptoms started, how strong they feel, what foods or drinks you had recently, and whether stress, poor sleep, or dehydration might also be involved.';
  }

  if (mode === 'calming') {
    return 'Thank you for sharing that. Let us slow down together. Try one long inhale for four counts, exhale for six, and tell me what feels heaviest right now.';
  }

  if (lower.includes('sleep') || lower.includes('insomnia')) {
    return 'Sleep strain stood out in what you shared. How many hours have you been sleeping lately, and is poor sleep affecting your mood, focus, or energy during the day?';
  }

  return 'I am here with you. Tell me more about your recent stress, sleep, fatigue, focus, and what has been hardest to manage.';
}

async function callOpenAIResponses(mode, userText) {
  const response = await fetch('https://api.openai.com/v1/responses', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${OPENAI_API_KEY}`,
    },
    body: JSON.stringify({
      model: OPENAI_MODEL,
      input: [
        {
          role: 'system',
          content: [{ type: 'input_text', text: buildSystemPrompt(mode) }],
        },
        {
          role: 'user',
          content: [{ type: 'input_text', text: userText }],
        },
      ],
      text: {
        format: {
          type: 'text',
        },
      },
    }),
  });

  if (!response.ok) {
    const body = await response.text();
    logger.error('OpenAI responses call failed', body);
    throw new Error(`responses_failed:${response.status}`);
  }

  const data = await response.json();
  return data.output_text || buildFallbackReply(mode, userText);
}

exports.voiceConversationTurn = onCall({ cors: true }, async (request) => {
  requireAuth(request);

  const mode = request.data?.mode || 'stressSupport';
  const userText = String(request.data?.userText || '').trim();

  if (!userText) {
    throw new HttpsError('invalid-argument', 'userText is required.');
  }

  try {
    if (!OPENAI_API_KEY) {
      return { assistantText: buildFallbackReply(mode, userText), source: 'fallback' };
    }

    const assistantText = await callOpenAIResponses(mode, userText);
    return {
      assistantText,
      source: 'openai_responses',
      model: OPENAI_MODEL,
    };
  } catch (error) {
    logger.error('voiceConversationTurn failed', error);
    return { assistantText: buildFallbackReply(mode, userText), source: 'fallback_on_error' };
  }
});

exports.createRealtimeSession = onCall({ cors: true }, async (request) => {
  requireAuth(request);

  if (!OPENAI_API_KEY) {
    throw new HttpsError(
      'failed-precondition',
      'OPENAI_API_KEY is not configured in Cloud Functions environment.',
    );
  }

  const response = await fetch('https://api.openai.com/v1/realtime/client_secrets', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${OPENAI_API_KEY}`,
    },
    body: JSON.stringify({
      expires_after: {
        anchor: 'created_at',
        seconds: 600,
      },
      session: {
        type: 'realtime',
        model: OPENAI_REALTIME_MODEL,
        voice: 'alloy',
        instructions:
          'You are Smart Health Assistant, a calm and empathetic health support voice companion. Do not claim diagnosis certainty. Escalate urgent symptoms immediately.',
      },
    }),
  });

  if (!response.ok) {
    const body = await response.text();
    logger.error('createRealtimeSession failed', body);
    throw new HttpsError('internal', 'Could not create a realtime client secret.');
  }

  const data = await response.json();
  return {
    client_secret: data.value || data.client_secret?.value || '',
    session: data.session || null,
    model: OPENAI_REALTIME_MODEL,
  };
});
