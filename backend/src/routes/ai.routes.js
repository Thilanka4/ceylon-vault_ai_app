const router = require('express').Router();
const controller = require('../controllers/ai.controller');

// POST /api/ai/categorize  { title: string, isExpense?: boolean }
router.post('/categorize', controller.categorize);

module.exports = router;
