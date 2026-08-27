const TransactionModel = require('../models/transaction.model');

// GET /api/dashboard/summary?year=2026&month=8
// Defaults to the current server month if no query params are given.
async function getSummary(req, res, next) {
    try {
        const now = new Date();
        const year = Number(req.query.year) || now.getFullYear();
        const month = Number(req.query.month) || now.getMonth() + 1;

        const summary = await TransactionModel.summaryForMonth(year, month);
        res.json({ year, month, ...summary });
    } catch (err) {
        next(err);
    }
}

module.exports = { getSummary };
