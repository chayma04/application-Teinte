// Cloudflare Worker. Secrets: GROQ_API_KEY, FIREBASE_API_KEY
export default {
  async fetch(req, env) {
    if (req.method !== 'POST') return new Response('Not found', { status: 404 });
    const idToken = (req.headers.get('Authorization') || '').replace('Bearer ', '');
    const check = await fetch(
      'https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=' + env.FIREBASE_API_KEY,
      { method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ idToken }) });
    if (!check.ok) return new Response('Unauthorized', { status: 401 });

    const body = await req.json();
    return fetch('https://api.groq.com/openai/v1/chat/completions', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json',
                 Authorization: 'Bearer ' + env.GROQ_API_KEY },
      body: JSON.stringify({
        model: env.GROQ_MODEL || 'qwen/qwen3.8-27b',
        messages: body.messages,
        temperature: 0.7,
        max_tokens: Math.min(body.max_tokens || 800, 1500),
      }),
    });
  },
};