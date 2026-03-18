# Voxa

Voxa is a cross-platform Flutter prototype for a real-time AI voice assistant. The app records speech, sends it to a Node.js backend for speech-to-text, generates a short GPT response with mood and intent detection, converts the reply to speech with Murf, and plays it back in-app.

## Stack

- Flutter frontend with Riverpod state management
- Express backend with OpenAI STT + GPT and Murf TTS
- Apple-like dark UI with animated mic interactions

## Folder structure

```text
lib/
  app/
  core/
  features/
backend/
  src/
    routes/
    services/
    utils/
```

## Backend setup

1. Move into the backend folder:

```bash
cd /Users/rehan/Desktop/Voxa/backend
```

2. Install dependencies:

```bash
npm install
```

3. Copy the environment template and add your keys:

```bash
cp .env.example .env
```

4. Start the backend:

```bash
npm run dev
```

The backend exposes:

- `POST /speech-to-text`
- `POST /ai-response`
- `POST /text-to-speech`
- `GET /health`

## Flutter setup

1. From the project root, fetch packages if needed:

```bash
cd /Users/rehan/Desktop/Voxa
flutter pub get
```

2. Start the app and point it to the backend:

Android emulator:

```bash
flutter run --dart-define=VOXA_API_BASE_URL=http://10.0.2.2:4000
```

iPhone simulator:

```bash
flutter run --dart-define=VOXA_API_BASE_URL=http://127.0.0.1:4000
```

Physical device:

```bash
flutter run --dart-define=VOXA_API_BASE_URL=http://YOUR_LOCAL_IP:4000
```

## Notes

- Replace the placeholder API keys in `backend/.env`.
- The Murf endpoint defaults to `https://api.murf.ai/v1/speech/generate` and returns an audio URL that the backend mirrors locally for playback.
- For Android local HTTP development, cleartext traffic is enabled in the manifest.
- The app records on first tap and processes on the second tap to keep the interaction simple and predictable.
# Voxa
