// AI transaction categorization, backed by Google Gemini.
//
// Two things were called out by the module lecturer and are addressed
// directly in this file:
//
//   1. Data privacy: sanitizeDescription() strips anything that could be
//      Personally Identifiable Information (PII) BEFORE the text ever
//      leaves this server. Only the sanitized merchant/description string
//      is sent to Gemini - never the amount, date, username, user id, or
//      any account/session identifier. See docs/AI_Data_Privacy_Strategy.md
//      for the full writeup used in the final report.
//   2. Prompt engineering / constrained output: the system prompt forces
//      Gemini to choose from a fixed category list, and generationConfig
//      additionally constrains the response with a JSON schema `enum`, so
//      the model literally cannot return a category that doesn't exist in
//      our database. This removes an entire class of "free text" failures.
//
// askAssistant() / monthlyInsights() remain stubbed - only categorization
// was required by the proposal's approved scope.

const EXPENSE_CATEGORIES = ['Food', 'Transport', 'Shopping', 'Bills', 'Entertainment', 'Health', 'Other Expense'];
const INCOME_CATEGORIES = ['Salary', 'Freelance', 'Other Income'];
const ALL_CATEGORIES = [...EXPENSE_CATEGORIES, ...INCOME_CATEGORIES];

const DEFAULT_MODEL = 'gemini-3.6-flash';
const REQUEST_TIMEOUT_MS = 15000;

const NOT_CONFIGURED_MESSAGE =
    'AI features are not configured yet. Add GEMINI_API_KEY to backend/.env, then restart the server.';

/**
 * Strips likely-PII from a raw transaction title before it is sent to any
 * external AI provider. This is intentionally conservative (it can over-
 * redact) because for a financial app, sending too little context to the
 * LLM is a far smaller problem than accidentally leaking a phone number,
 * NIC, or account number.
 */
function sanitizeDescription(rawTitle) {
    let text = String(rawTitle || '');

    // Email addresses
    text = text.replace(/[\w.+-]+@[\w-]+\.[\w.-]+/g, '[redacted]');

    // Long digit runs: covers Sri Lankan mobile numbers (07XXXXXXXX),
    // NIC numbers (9 digits + V/X, or 12 digits), bank account numbers,
    // card numbers, OTPs, etc. A legitimate transaction title should not
    // need to contain a run of 6+ digits.
    text = text.replace(/\d[\d\s-]{5,}\d/g, '[redacted]');
    text = text.replace(/\b\d{6,}\b/g, '[redacted]');

    // Common explicit PII labels followed by a value, just in case the
    // digit-run rule above doesn't catch a short id (e.g. "NIC: 123456V").
    text = text.replace(/\b(nic|acc(?:ount)?\s*no\.?|a\/c|card\s*no\.?|passport)\s*[:#]?\s*\S+/gi, '[redacted]');

    // Collapse whitespace left behind by redactions.
    text = text.replace(/\s{2,}/g, ' ').trim();

    return text || '(no description)';
}

function categoriesFor(isExpense) {
    if (isExpense === true) return EXPENSE_CATEGORIES;
    if (isExpense === false) return INCOME_CATEGORIES;
    return ALL_CATEGORIES;
}

function buildSystemInstruction(allowedCategories) {
    return [
        'You are a strict transaction categorizer for a Sri Lankan personal finance app called Ceylon Vault.',
        'You will be given a short, sanitized transaction description (merchant name or purpose only - never personal data).',
        `You MUST classify it into exactly one of the following categories: ${allowedCategories.join(', ')}.`,
        'Rules:',
        '- Respond with ONLY the category name, exactly as written above (same spelling and case).',
        '- Never invent a category that is not in the list.',
        '- If genuinely unsure, choose "Other Expense" or "Other Income" (whichever is in the allowed list) rather than guessing wildly.',
        '- Sri Lankan context clues you should use: PickMe/Uber/tuk tuk/bus/train/fuel => Transport; Keells/Cargills/Arpico/restaurants/food delivery => Food; CEB/LECO/water board/Dialog/Mobitel/SLT/Hutch bills => Bills; hospitals/pharmacies/channeling => Health; Odel/Daraz/clothing/electronics => Shopping; cinema/streaming/gaming => Entertainment.'
    ].join('\n');
}

async function callGemini(sanitizedTitle, allowedCategories) {
    const apiKey = process.env.GEMINI_API_KEY;
    if (!apiKey) {
        throw Object.assign(new Error(NOT_CONFIGURED_MESSAGE), { status: 501 });
    }
    const model = process.env.GEMINI_MODEL || DEFAULT_MODEL;
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`;

    const body = {
        systemInstruction: { parts: [{ text: buildSystemInstruction(allowedCategories) }] },
        contents: [{ parts: [{ text: `Transaction description: "${sanitizedTitle}"` }] }],
        generationConfig: {
            temperature: 0,
            responseMimeType: 'application/json',
            responseSchema: {
                type: 'OBJECT',
                properties: {
                    category: { type: 'STRING', enum: allowedCategories }
                },
                required: ['category']
            }
        }
    };

    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), REQUEST_TIMEOUT_MS);

    let response;
    try {
        response = await fetch(url, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(body),
            signal: controller.signal
        });
    } catch (err) {
        throw Object.assign(new Error(`Could not reach Gemini API: ${err.message}`), { status: 502 });
    } finally {
        clearTimeout(timeout);
    }

    if (!response.ok) {
        const errText = await response.text().catch(() => '');
        throw Object.assign(
            new Error(`Gemini API error (${response.status}): ${errText.slice(0, 300)}`),
            // status: what the app's own API responds with to its callers.
            // upstreamStatus: the real Gemini HTTP status, so callers that
            // care (like the evaluation script) can tell a 429 rate-limit
            // apart from a genuine failure and retry instead of giving up.
            { status: 502, upstreamStatus: response.status }
        );
    }

    const data = await response.json();
    const rawText = data?.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!rawText) {
        throw Object.assign(new Error('Gemini API returned an empty response'), { status: 502 });
    }

    let parsed;
    try {
        parsed = JSON.parse(rawText);
    } catch (err) {
        throw Object.assign(new Error(`Gemini API returned non-JSON output: ${rawText.slice(0, 200)}`), { status: 502 });
    }

    if (!parsed.category || !allowedCategories.includes(parsed.category)) {
        throw Object.assign(new Error(`Gemini API returned an unrecognized category: ${parsed.category}`), { status: 502 });
    }

    return parsed.category;
}

/**
 * @param {string} title - raw transaction title as typed by the user
 * @param {{ isExpense?: boolean }} opts - narrows the allowed category list
 * @returns {Promise<{ category: string, sanitizedInput: string }>}
 */
async function categorizeTransaction(title, opts = {}) {
    const sanitizedInput = sanitizeDescription(title);
    const allowedCategories = categoriesFor(opts.isExpense);
    const category = await callGemini(sanitizedInput, allowedCategories);
    return { category, sanitizedInput };
}

async function askAssistant(/* question */) {
    throw Object.assign(new Error('Not implemented - out of scope for the approved proposal.'), { status: 501 });
}

async function monthlyInsights(/* year, month */) {
    throw Object.assign(new Error('Not implemented - out of scope for the approved proposal.'), { status: 501 });
}

module.exports = {
    categorizeTransaction,
    askAssistant,
    monthlyInsights,
    // exported for the evaluation script and for unit tests
    sanitizeDescription,
    EXPENSE_CATEGORIES,
    INCOME_CATEGORIES,
    ALL_CATEGORIES
};
