const MODEL = process.env.GROQ_MODEL || 'openai/gpt-oss-120b';
const BACKUP_MODEL = process.env.GROQ_BACKUP_MODEL || 'qwen/qwen3.8-27b';

/** Milliseconds each model gets, and the longest wait for a free place. */
const TIMEOUT = 15_000;
const MAX_WAIT = 12_000;

/** Both models are out of words for this minute. */
class AiBusy extends Error {}

/** How long Groq asks to wait ("Please try again in 11.88s"), or null. */
function waitOf(e) {
  if (e.status !== 429) return null;
  const m = /try again in (?:(\d+)m)?([\d.]+)(ms|s)/i.exec(e.message || '');
  if (!m) return Infinity;
  return Number(m[1] || 0) * 60_000 + Number(m[2]) * (m[3] === 'ms' ? 1 : 1000);
}

/** The answer to [messages] as text ('' when empty). Throws when no model answers. */
async function askAi(groq, messages) {
  const ask = async (model) => {
    const completion = await groq.chat.completions.create(
      {
        model,
        messages,
        temperature: 0.3,
        max_completion_tokens: 1800,
        // Think briefly: enough for gardening, and the answer comes sooner.
        ...(model.includes('gpt-oss') ? { reasoning_effort: 'low' } : {}),
        ...(model.includes('qwen') ? { reasoning_effort: 'none' } : {}),
      },
      { timeout: TIMEOUT, maxRetries: 0 },
    );
    return completion.choices?.[0]?.message?.content?.trim() || '';
  };

  let error = null;
  const waits = [];
  for (const model of [MODEL, BACKUP_MODEL]) {
    try {
      const text = await ask(model);
      if (text) return text;
    } catch (e) {
      error = e;
      const wait = waitOf(e);
      if (wait !== null) waits.push([wait, model]);
      console.warn(`AI: ${model} did not answer (${e.status || e.name}).`);
    }
  }
  if (!waits.length) {
    if (error) throw error;
    return '';
  }
  const [wait, model] = waits.sort((a, b) => a[0] - b[0])[0];
  if (wait > MAX_WAIT) throw new AiBusy('The AI is busy, try again in a minute.');
  await new Promise((r) => setTimeout(r, wait + 300));
  try {
    return await ask(model);
  } catch (e) {
    if (e.status === 429) throw new AiBusy('The AI is busy, try again in a minute.');
    throw e;
  }
}

module.exports = { askAi, AiBusy };
