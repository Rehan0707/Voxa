import express from 'express';
import multer from 'multer';

import { generateAssistantReply, transcribeAudio } from '../services/geminiService.js';
import { synthesizeSpeech } from '../services/murfService.js';
import { asyncHandler } from '../utils/asyncHandler.js';

export const assistantRouter = express.Router();

const upload = multer({ dest: 'uploads/' });

assistantRouter.post(
  '/speech-to-text',
  upload.single('audio'),
  asyncHandler(async (request, response) => {
    if (!request.file) {
      response.status(400).json({ error: 'Audio file is required.' });
      return;
    }

    const transcript = await transcribeAudio(request.file.path, request.file.originalname);
    response.json({ transcript });
  }),
);

assistantRouter.post(
  '/ai-response',
  asyncHandler(async (request, response) => {
    const { transcript, locale, history } = request.body;

    if (!transcript) {
      response.status(400).json({ error: 'Transcript is required.' });
      return;
    }

    const reply = await generateAssistantReply({ transcript, locale, history });
    response.json(reply);
  }),
);

assistantRouter.post(
  '/text-to-speech',
  asyncHandler(async (request, response) => {
    const { text, voiceId, locale } = request.body;

    if (!text) {
      response.status(400).json({ error: 'Text is required.' });
      return;
    }

    const audioPayload = await synthesizeSpeech({ text, voiceId, locale });
    response.json(audioPayload);
  }),
);

assistantRouter.use((error, _request, response, _next) => {
  console.error(error);
  response.status(500).json({
    error: error?.message || 'Unexpected backend error.',
  });
});
