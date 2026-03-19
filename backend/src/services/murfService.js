import fs from 'fs';
import path from 'path';
import { randomUUID } from 'crypto';
import { fileURLToPath } from 'url';

import axios from 'axios';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const audioDir = path.join(__dirname, '../../public/audio');

export async function synthesizeSpeech({ text, voiceId, locale }) {
  assertEnv('MURF_API_KEY');
  const startTime = Date.now();

  try {
    await fs.promises.mkdir(audioDir, { recursive: true });

    const murfResponse = await axios.post(
      process.env.MURF_TTS_API_URL || 'https://api.murf.ai/v1/speech/generate',
      {
        text,
        voiceId: voiceId || process.env.MURF_VOICE_ID || 'en-US-ken',
        locale: locale || process.env.MURF_LOCALE || 'en-US',
        ...(process.env.MURF_STYLE ? { style: process.env.MURF_STYLE } : {}),
        format: 'MP3',
        sampleRate: 44100,
      },
      {
        headers: {
          'api-key': process.env.MURF_API_KEY,
          'Content-Type': 'application/json',
        },
      },
    );

    const remoteAudioUrl = murfResponse.data.audioFile;
    if (!remoteAudioUrl) {
      throw new Error('Murf did not return an audio file URL.');
    }

    const fileName = `${randomUUID()}.mp3`;
    const outputPath = path.join(audioDir, fileName);

    const audioDownload = await axios.get(remoteAudioUrl, {
      responseType: 'stream',
    });

    await new Promise((resolve, reject) => {
      const writer = fs.createWriteStream(outputPath);
      audioDownload.data.pipe(writer);
      writer.on('finish', resolve);
      writer.on('error', reject);
    });

    const appBaseUrl = process.env.APP_BASE_URL || `http://localhost:${process.env.PORT || 4000}`;
    const latency = Date.now() - startTime;
    console.log(`[Murf TTS] Synthesis complete in ${latency}ms for text: "${text.substring(0, 30)}..."`);

    return {
      audioUrl: `${appBaseUrl}/audio/${fileName}`,
      latency,
    };
  } catch (error) {
    if (error.response) {
      console.error('Murf API Error:', JSON.stringify(error.response.data, null, 2));
    }
    throw error;
  }
}

function assertEnv(key) {
  if (!process.env[key]) {
    throw new Error(`Missing required environment variable: ${key}`);
  }
}
