const { env } = require('../../config/env');

const chat = async ({ message }) => {
  if (!message) {
    const error = new Error('Message is required');
    error.statusCode = 400;
    throw error;
  }

  if (!env.geminiApiKey) {
    const error = new Error('GEMINI_API_KEY is not configured on the backend');
    error.statusCode = 503;
    throw error;
  }

  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${env.geminiModel}:generateContent?key=${env.geminiApiKey}`;

  const response = await fetch(endpoint, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents: [
        {
          role: 'user',
          parts: [{ text: message }]
        }
      ]
    })
  });

  const data = await response.json();

  if (!response.ok) {
    const error = new Error(data.error?.message || 'Gemini API request failed');
    error.statusCode = response.status;
    throw error;
  }

  const text = data.candidates?.[0]?.content?.parts?.map((part) => part.text).filter(Boolean).join('\n') || '';

  return {
    reply: text,
    raw: data
  };
};

module.exports = { chat };
