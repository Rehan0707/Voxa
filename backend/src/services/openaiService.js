import fs from 'fs';
import OpenAI from 'openai';

// Sends recorded audio to OpenAI speech-to-text and returns plain text.
export async function transcribeAudio(filePath, originalName) {
  assertEnv('OPENAI_API_KEY');
  const client = createClient();

  try {
    const transcription = await client.audio.transcriptions.create({
      file: fs.createReadStream(filePath),
      model: 'whisper-1',
      filename: originalName || 'voxa-recording.m4a',
    });

    return transcription.text?.trim() || '';
  } finally {
    fs.promises.unlink(filePath).catch(() => {});
  }
}

// Prompts the LLM to produce a short reply plus structured mood and intent tags.
export async function generateAssistantReply({ transcript, locale }) {
  assertEnv('OPENAI_API_KEY');
  const client = createClient();

  const response = await client.chat.completions.create({
    model: process.env.OPENAI_MODEL || 'gpt-4o-mini',
    messages: [
      {
        role: 'system',
        content: 'You are Voxa, a warm real-time AI voice assistant. Reply in 2 to 3 short sentences. Detect the user mood and intent. Offer one practical suggestion. Return valid JSON with keys response, mood, intent, suggestion.',
      },
      {
        role: 'user',
        content: `Locale: ${locale || 'en-US'}\nUser transcript: ${transcript}`,
      },
    ],
    response_format: { type: 'json_object' },
  });

  const output = response.choices[0].message.content || '{}';
  return JSON.parse(output);
}

function createClient() {
  return new OpenAI({
    apiKey: process.env.OPENAI_API_KEY,
  });
}

function assertEnv(key) {
  if (!process.env[key]) {
    throw new Error(`Missing required environment variable: ${key}`);
  }
}
