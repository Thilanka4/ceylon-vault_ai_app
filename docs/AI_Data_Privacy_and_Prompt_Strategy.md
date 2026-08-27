# AI Data Privacy, Prompt Engineering, and Evaluation Strategy

This document responds directly to two points raised by the module lecturer
during proposal review: (1) data privacy / PII exposure to the external LLM
API, and (2) a quantitative evaluation strategy for the AI categorization
feature. It is written to be copied into the final project report almost
as-is, with the actual accuracy number filled in once `scripts/evaluate-ai.js`
has been run against a real Gemini API key.

## 1. What data is sent to the AI provider

Ceylon Vault's AI feature is a single function: given a transaction's title
(e.g. "Keells Grocery"), suggest which of the app's fixed categories it
belongs to. The **only** data sent to Google's Gemini API for this feature is
the transaction title text, after sanitization (see below). Specifically,
the following are **never** sent to the AI provider under any circumstance:

- The user's username, user id, or any authentication token
- The transaction amount, date, or id
- The category the user manually chose (if any)
- Any other transaction in the user's history (each categorization call is
  stateless and independent)

The sanitization and API call both happen entirely on the backend server
(`backend/src/services/ai.service.js`); the Gemini API key itself lives only
in the server's `.env` file and is never exposed to the mobile app.

## 2. Sanitization strategy (PII removal)

Before a transaction title is sent to Gemini, it passes through
`sanitizeDescription()`, which applies the following rules, in order:

1. **Email addresses** are replaced with `[redacted]`.
2. **Long digit runs (6 or more digits, with or without spaces/dashes)** are
   replaced with `[redacted]`. This is deliberately broad: it covers Sri
   Lankan mobile numbers (`07XXXXXXXX`), NIC numbers (9 digits + `V`/`X`, or
   the newer 12-digit format), bank account numbers, card numbers, and OTP
   codes - none of which should legitimately appear in a transaction title,
   but which a user might accidentally paste in.
3. **Explicit PII labels** such as `NIC:`, `A/C`, `Account No.`, `Card No.`,
   or `Passport` followed by a value are redacted as an additional safety
   net, in case a short identifier slips past rule 2.
4. Redundant whitespace left behind by redaction is collapsed.

The design principle is deliberately conservative: **over-redacting a
transaction title costs nothing** (Gemini still has enough context - the
merchant/vendor name - to categorize correctly), whereas **under-redacting
could leak PII to a third-party API**, which is unacceptable for a personal
finance application. This trade-off is the justification for why the digit-run
threshold is set as low as 6 digits.

Note that ordinary merchant names ("Keells", "PickMe", "CEB") are not treated
as PII - they identify a business, not the user - and are passed through
unchanged, since the categorization feature would be useless without them.

## 3. Prompt engineering: constraining the LLM's output

Two independent mechanisms constrain Gemini's response so that it can only
ever return a category that actually exists in the app's database:

1. **System prompt.** Gemini is given an explicit instruction listing every
   valid category name for the transaction's type (expense or income), told
   to respond with only the category name, told never to invent a new
   category, and given short Sri Lankan context hints (e.g. "PickMe/Uber/tuk
   tuk => Transport") to improve real-world accuracy for local merchant
   names that a generic model may not recognize well.
2. **Structured output / JSON schema enum.** Independently of the prompt
   text, the API request's `generationConfig.responseSchema` restricts the
   `category` field to an `enum` of the exact allowed category strings. This
   is a model-level constraint, not just an instruction the model could
   ignore - Gemini's structured output feature will only produce one of the
   listed values.

Combining both (prompt-level instruction + schema-level constraint) was a
deliberate choice: relying on the system prompt alone can still occasionally
produce a slightly-off answer (extra punctuation, a synonym, wrong casing);
the schema constraint removes that failure mode entirely, so the backend
never has to guess-match a free-text response back to a category id.

## 4. Quantitative evaluation strategy

To measure how well the categorization prompt actually performs (rather than
asserting it works), `backend/src/data/ai-eval-dataset.json` contains 100
hand-labeled, realistic Sri Lankan transaction descriptions - 10 for each of
the app's 10 categories (Food, Transport, Shopping, Bills, Entertainment,
Health, Other Expense, Salary, Freelance, Other Income). Examples include
"Keells Super Grocery" (Food), "PickMe Ride to Office" (Transport), "CEB
Electricity Bill" (Bills), and "Upwork Freelance Payment" (Freelance).

`backend/scripts/evaluate-ai.js` runs every entry through the real
`categorizeTransaction()` function (the same code path the app uses), compares
the AI's predicted category against the labeled expected category, and
reports:

- **Overall accuracy**: correct predictions / 100, as a percentage.
- **Per-category accuracy**: a breakdown showing which categories the model
  handles well versus poorly, which is more informative for the report than
  a single aggregate number (e.g. it may reveal that "Other Expense" is
  harder to classify correctly than "Food", since it is a catch-all).

The script also writes a full machine-readable report to
`backend/reports/ai-evaluation-report.json`, including every individual
prediction, so specific errors can be discussed in the report (e.g. quoting
a transaction the model miscategorized and reasoning about why).

**To reproduce:** add a Gemini API key to `backend/.env`, then run
`node scripts/evaluate-ai.js` from the `backend/` folder.

_Actual accuracy result: to be filled in after running the script with a
real API key -->_ **___% overall accuracy** _(see
`backend/reports/ai-evaluation-report.json` for the full breakdown)._
