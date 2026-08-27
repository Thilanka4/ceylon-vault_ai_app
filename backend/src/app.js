const express = require('express');
const cors = require('cors');

const requestLogger = require('./middleware/requestLogger');
const { errorHandler, notFoundHandler } = require('./middleware/errorHandler');
const { requireAuth } = require('./middleware/auth');

const authRouter = require('./routes/auth.routes');
const transactionsRouter = require('./routes/transactions.routes');
const categoriesRouter = require('./routes/categories.routes');
const dashboardRouter = require('./routes/dashboard.routes');
const aiRouter = require('./routes/ai.routes');

const app = express();

app.use(cors());
app.use(express.json());
app.use(requestLogger);

app.get('/api/health', (req, res) => {
    res.json({ success: true, message: 'Ceylon Vault API is running' });
});

// Public - no token required
app.use('/api/auth', authRouter);

// Everything below requires a valid "Authorization: Bearer <token>" header
app.use('/api/transactions', requireAuth, transactionsRouter);
app.use('/api/categories', requireAuth, categoriesRouter);
app.use('/api/dashboard', requireAuth, dashboardRouter);
app.use('/api/ai', requireAuth, aiRouter);

app.use(notFoundHandler);
app.use(errorHandler);

module.exports = app;
