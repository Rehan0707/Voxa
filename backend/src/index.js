import cors from 'cors';
import dotenv from 'dotenv';
import express from 'express';
import path from 'path';
import { fileURLToPath } from 'url';

import { assistantRouter } from './routes/assistantRoutes.js';

dotenv.config();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const app = express();
const port = Number(process.env.PORT || 4000);

app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use('/audio', express.static(path.join(__dirname, '../public/audio')));
app.use('/', assistantRouter);

app.get('/health', (_request, response) => {
  response.json({ ok: true, service: 'voxa-backend' });
});

app.listen(port, () => {
  console.log(`Voxa backend listening on http://localhost:${port}`);
});
