const TransactionModel = require('../models/transaction.model');

function validateBody(body) {
    const errors = [];
    if (!body.title || typeof body.title !== 'string' || !body.title.trim()) {
        errors.push('title is required');
    }
    if (body.amount === undefined || Number.isNaN(Number(body.amount))) {
        errors.push('amount must be a number');
    }
    if (!body.date || Number.isNaN(Date.parse(body.date))) {
        errors.push('date must be a valid date (YYYY-MM-DD)');
    }
    return errors;
}

// Flutter's TransactionModel.toJson() sends: id, iconName, title, date, expense, amount, category_id
function fromRequestBody(body) {
    return {
        title: body.title.trim(),
        amount: Number(body.amount),
        isExpense: body.expense === true || body.expense === 1 || body.expense === '1',
        categoryId: Number(body.category_id) || 1,
        date: body.date.slice(0, 10)
    };
}

async function getAll(req, res, next) {
    try {
        const transactions = await TransactionModel.findAll();
        res.json(transactions);
    } catch (err) {
        next(err);
    }
}

async function getOne(req, res, next) {
    try {
        const transaction = await TransactionModel.findById(req.params.id);
        if (!transaction) {
            return res.status(404).json({ success: false, message: 'Transaction not found' });
        }
        res.json(transaction);
    } catch (err) {
        next(err);
    }
}

async function createOne(req, res, next) {
    try {
        const errors = validateBody(req.body);
        if (errors.length) {
            return res.status(400).json({ success: false, message: errors.join(', ') });
        }
        const created = await TransactionModel.create(fromRequestBody(req.body));
        res.status(201).json({ success: true, message: 'Transaction created', data: created });
    } catch (err) {
        next(err);
    }
}

async function updateOne(req, res, next) {
    try {
        const existing = await TransactionModel.findById(req.params.id);
        if (!existing) {
            return res.status(404).json({ success: false, message: 'Transaction not found' });
        }
        const errors = validateBody(req.body);
        if (errors.length) {
            return res.status(400).json({ success: false, message: errors.join(', ') });
        }
        const updated = await TransactionModel.update(req.params.id, fromRequestBody(req.body));
        res.json({ success: true, message: 'Transaction updated', data: updated });
    } catch (err) {
        next(err);
    }
}

async function deleteOne(req, res, next) {
    try {
        const deleted = await TransactionModel.remove(req.params.id);
        if (!deleted) {
            return res.status(404).json({ success: false, message: 'Transaction not found' });
        }
        res.json({ success: true, message: 'Transaction deleted' });
    } catch (err) {
        next(err);
    }
}

module.exports = { getAll, getOne, createOne, updateOne, deleteOne };
