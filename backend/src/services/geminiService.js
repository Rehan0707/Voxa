import { GoogleGenerativeAI } from '@google/generative-ai';
import fs from 'fs';

let genAI;

function getGenAI() {
  if (!genAI) {
    const apiKey = process.env.GOOGLE_API_KEY;
    if (!apiKey) throw new Error('Missing GOOGLE_API_KEY environment variable.');
    genAI = new GoogleGenerativeAI(apiKey, 'v1');
  }
  return genAI;
}

export async function transcribeAudio(filePath, originalName) {
  const modelName = process.env.GEMINI_MODEL || 'gemini-2.0-flash';
  const model = getGenAI().getGenerativeModel({ model: modelName });

  try {
    const data = await fs.promises.readFile(filePath);
    const result = await model.generateContent([
      {
        inlineData: {
          data: data.toString('base64'),
          mimeType: 'audio/m4a', // Default to m4a or detect from originalName
        },
      },
      'Transcribe the above audio precisely. Only return the transcript text, no extra commentary.',
    ]);

    return result.response.text()?.trim() || '';
  } catch (error) {
    console.error('Gemini Transcription Error:', error);
    throw error;
  } finally {
    fs.promises.unlink(filePath).catch(() => {});
  }
}

export async function generateAssistantReply({ transcript, locale, history = [] }) {
  const modelName = process.env.GEMINI_MODEL || 'gemini-2.0-flash';
  const model = getGenAI().getGenerativeModel({ 
    model: modelName,
    generationConfig: { responseMimeType: 'application/json' }
  });

  const historyText = history.slice(0, 5).map(h => `User: ${h.transcript}\nVoxa: ${h.response}`).join('\n');

  const prompt = `You are Voxa, an intelligent action-oriented voice assistant.
  Current Context:
  ${historyText}

  Recognize these intents:
  - UBER_BOOKING: If user wants a ride. Check if "destination" is provided.
  - AMAZON_SEARCH: If user wants to shop.
  - BLINKIT_ORDER: If user wants groceries.
  - GENERAL: For other queries.

  Behavior:
  1. If UBER_BOOKING and destination missing, ask "Where would you like to go?".
  2. If UBER_BOOKING and destination exists, PROVIDE MOCKED OPTIONS (UberGo: $12, UberXL: $22) in 'actionData'.
  3. If AMAZON_SEARCH, provide 3 mocked products with prices in 'actionData'.
  4. If BLINKIT_ORDER, confirm the item and provide price in 'actionData'.

  Reply in 1 to 2 short sentences.
  Return valid JSON with keys: response, mood, intent, suggestion, actionData (object or null).

  Locale: ${locale || 'en-US'}
  User transcript: ${transcript}`;

  const result = await model.generateContent(prompt);
  const output = result.response.text() || '{}';
  return JSON.parse(output);
}
