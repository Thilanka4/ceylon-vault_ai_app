// Quantitative AI evaluation script (addresses the lecturer's feedback
// point: "define a quantitative testing strategy for the AI module").
//
// Usage (from the backend/ folder):
//   node scripts/evaluate-ai.js
//
// Requires GEMINI_API_KEY to be set in .env. Runs every entry in
// src/data/ai-eval-dataset.json through the real categorizeTransaction()
// function, compares the AI's answer to the labeled expected category,
// and writes a report to reports/ai-evaluation-report.json plus a
// console summary (overall accuracy % and a per-category breakdown) -
// this is the number to quote in the final report.

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const fs = require('fs');
const path = require('path');
const aiService = require('../src/services/ai.service');

const DATASET_PATH = path.join(__dirname, '..', 'src', 'data', 'ai-eval-dataset.json');
const REPORT_DIR = path.join(__dirname, '..', 'reports');
const REPORT_PATH = path.join(REPORT_DIR, 'ai-evaluation-report.json');
const DELAY_BETWEEN_CALLS_MS = 4000; // free-tier quotas are easy to trip - pace calls conservatively
const MAX_RETRIES_PER_ITEM = 5;
const RETRY_BASE_DELAY_MS = 8000; // 8s, 16s, 32s, 64s, 90s(capped)

function sleep(ms) {
    return new Promise((resolve) => setTimeout(resolve, ms));
}

function isRateLimitError(err) {
    return err && (err.upstreamStatus === 429 || /\(429\)/.test(err.message || ''));
}

// Wraps a single categorization call with retry-with-backoff specifically
// for HTTP 429 ("quota exceeded") responses, which are a free-tier rate
// limit, not a real model failure - retrying after a wait is the correct
// response, not counting the item as wrong.
async function categorizeWithRetry(item) {
    for (let attempt = 0; attempt <= MAX_RETRIES_PER_ITEM; attempt++) {
        try {
            return await aiService.categorizeTransaction(item.title, { isExpense: item.isExpense });
        } catch (err) {
            if (isRateLimitError(err) && attempt < MAX_RETRIES_PER_ITEM) {
                const waitMs = Math.min(90000, RETRY_BASE_DELAY_MS * Math.pow(2, attempt));
                console.log(`  -> rate limited, waiting ${Math.round(waitMs / 1000)}s before retry ${attempt + 1}/${MAX_RETRIES_PER_ITEM}...`);
                await sleep(waitMs);
                continue;
            }
            throw err;
        }
    }
}

async function main() {
    if (!process.env.GEMINI_API_KEY) {
        console.error('GEMINI_API_KEY is not set in backend/.env - add it first, then re-run this script.');
        process.exit(1);
    }

    const dataset = JSON.parse(fs.readFileSync(DATASET_PATH, 'utf8'));
    console.log(`Loaded ${dataset.length} labeled transactions. Running through Gemini...\n`);

    const results = [];
    let correct = 0;

    for (let i = 0; i < dataset.length; i++) {
        const item = dataset[i];
        let predicted = null;
        let error = null;

        try {
            const outcome = await categorizeWithRetry(item);
            predicted = outcome.category;
        } catch (err) {
            error = err.message;
        }

        const isCorrect = predicted === item.expectedCategory;
        if (isCorrect) correct++;

        results.push({
            title: item.title,
            expectedCategory: item.expectedCategory,
            predictedCategory: predicted,
            correct: isCorrect,
            error
        });

        const status = error ? `ERROR (${error})` : isCorrect ? 'correct' : `WRONG (got "${predicted}")`;
        console.log(`[${i + 1}/${dataset.length}] "${item.title}" -> expected "${item.expectedCategory}" - ${status}`);

        if (i < dataset.length - 1) await sleep(DELAY_BETWEEN_CALLS_MS);
    }

    const accuracy = (correct / dataset.length) * 100;

    const perCategory = {};
    for (const r of results) {
        const key = r.expectedCategory;
        perCategory[key] = perCategory[key] || { total: 0, correct: 0 };
        perCategory[key].total++;
        if (r.correct) perCategory[key].correct++;
    }

    console.log('\n--- Summary ---');
    console.log(`Overall accuracy: ${correct}/${dataset.length} (${accuracy.toFixed(1)}%)`);
    console.log('\nPer-category accuracy:');
    for (const [category, stats] of Object.entries(perCategory)) {
        const pct = ((stats.correct / stats.total) * 100).toFixed(1);
        console.log(`  ${category.padEnd(16)} ${stats.correct}/${stats.total}  (${pct}%)`);
    }

    if (!fs.existsSync(REPORT_DIR)) fs.mkdirSync(REPORT_DIR, { recursive: true });
    fs.writeFileSync(
        REPORT_PATH,
        JSON.stringify({ generatedAt: new Date().toISOString(), accuracy, correct, total: dataset.length, perCategory, results }, null, 2)
    );
    console.log(`\nFull report written to ${REPORT_PATH} - attach this (or its numbers) to your final report.`);
}

main().catch((err) => {
    console.error('Evaluation run failed:', err);
    process.exit(1);
});
