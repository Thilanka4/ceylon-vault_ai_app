const aiService = require('../services/ai.service');
const CategoryModel = require('../models/category.model');

async function categorize(req, res, next) {
    try {
        const { title, isExpense } = req.body;
        if (!title || typeof title !== 'string' || !title.trim()) {
            return res.status(400).json({ success: false, message: 'title is required' });
        }

        const normalizedIsExpense =
            isExpense === true || isExpense === 1 || isExpense === '1' ? true :
            isExpense === false || isExpense === 0 || isExpense === '0' ? false :
            undefined;

        const result = await aiService.categorizeTransaction(title, { isExpense: normalizedIsExpense });
        const category = await CategoryModel.findByName(result.category);

        res.json({
            success: true,
            data: {
                categoryName: result.category,
                categoryId: category ? category.id : null,
                // Returned for transparency - lets the app/tester see exactly
                // what text was sent to the AI provider (never the raw title
                // if it contained anything redacted).
                sanitizedInput: result.sanitizedInput
            }
        });
    } catch (err) {
        if (err.status) {
            return res.status(err.status).json({ success: false, message: err.message });
        }
        next(err);
    }
}

module.exports = { categorize };
