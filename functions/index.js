const functions = require('firebase-functions');
const express = require('express');
const cors = require('cors');

const app = express();
app.use(cors({ origin: true }));
app.use(express.json({ limit: '20mb' }));

const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
const MODEL = 'models/gemini-1.5-flash-latest';

function buildTextContent(text) {
  return {
    role: 'user',
    parts: [
      {
        text,
      },
    ],
  };
}

function buildImageContent(imageBase64, mimeType) {
  return {
    role: 'user',
    parts: [
      {
        inlineData: {
          mimeType,
          data: imageBase64,
        },
      },
    ],
  };
}

async function callGemini(contents) {
  if (!GEMINI_API_KEY) {
    throw new Error('Gemini API key is not configured on the backend.');
  }

  const response = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent`,
    {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': GEMINI_API_KEY,
      },
      body: JSON.stringify({
        model: MODEL,
        contents,
      }),
    }
  );

  const payload = await response.json();
  if (!response.ok) {
    const errorMessage = payload?.error?.message || JSON.stringify(payload);
    throw new Error(`Gemini API error (${response.status}): ${errorMessage}`);
  }

  return payload;
}

function extractText(output) {
  if (!output || !Array.isArray(output.candidates) || output.candidates.length === 0) {
    return '';
  }

  const candidate = output.candidates[0];
  if (!candidate?.content?.parts) {
    return '';
  }

  return candidate.content.parts
    .filter((part) => typeof part.text === 'string')
    .map((part) => part.text)
    .join('');
}

app.post('/chat', async (req, res) => {
  try {
    const prompt = req.body?.prompt?.toString()?.trim();
    if (!prompt) {
      return res.status(400).json({ error: 'Missing prompt.' });
    }

    const output = await callGemini([buildTextContent(prompt)]);
    const text = extractText(output);

    return res.status(200).json({ text: text || 'No response returned by Gemini.' });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

app.post('/image', async (req, res) => {
  try {
    const prompt = req.body?.prompt?.toString()?.trim();
    const imageBase64 = req.body?.imageBase64?.toString()?.trim();
    const mimeType = req.body?.mimeType?.toString()?.trim() ?? 'image/jpeg';

    if (!prompt || !imageBase64) {
      return res.status(400).json({ error: 'Missing prompt or imageBase64.' });
    }

    const output = await callGemini([
      buildTextContent(prompt),
      buildImageContent(imageBase64, mimeType),
    ]);

    const text = extractText(output);
    return res.status(200).json({ text: text || 'No response returned by Gemini.' });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

exports.api = functions.https.onRequest(app);
