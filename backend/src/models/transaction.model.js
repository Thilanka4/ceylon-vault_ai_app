const { pool } = require('../config/db');

// Column aliases map the DB's snake_case schema onto the field names the
// Flutter TransactionModel already expects (see mobile/lib/data/model/transaction_model.dart):
//   id, title, date, expense (0/1), amount
const SELECT_COLUMNS = `
    id,
    title,
    amount,
    is_expense AS expense,
    category_id,
    txn_date AS date
`;

async function findAll() {
    const [rows] = await pool.query(
        `SELECT ${SELECT_COLUMNS} FROM transactions ORDER BY txn_date DESC, id DESC`
    );
    return rows;
}

async function findById(id) {
    const [rows] = await pool.query(
        `SELECT ${SELECT_COLUMNS} FROM transactions WHERE id = ?`,
        [id]
    );
    return rows[0] || null;
}

async function create({ title, amount, isExpense, categoryId, date }) {
    const [result] = await pool.query(
        `INSERT INTO transactions (title, amount, is_expense, category_id, txn_date)
         VALUES (?, ?, ?, ?, ?)`,
        [title, amount, isExpense ? 1 : 0, categoryId, date]
    );
    return findById(result.insertId);
}

async function update(id, { title, amount, isExpense, categoryId, date }) {
    await pool.query(
        `UPDATE transactions
         SET title = ?, amount = ?, is_expense = ?, category_id = ?, txn_date = ?
         WHERE id = ?`,
        [title, amount, isExpense ? 1 : 0, categoryId, date, id]
    );
    return findById(id);
}

async function remove(id) {
    const [result] = await pool.query('DELETE FROM transactions WHERE id = ?', [id]);
    return result.affectedRows > 0;
}

async function summaryForMonth(year, month) {
    const [rows] = await pool.query(
        `SELECT
            COALESCE(SUM(CASE WHEN is_expense = 0 THEN amount ELSE 0 END), 0) AS totalIncome,
            COALESCE(SUM(CASE WHEN is_expense = 1 THEN amount ELSE 0 END), 0) AS totalExpense
         FROM transactions
         WHERE YEAR(txn_date) = ? AND MONTH(txn_date) = ?`,
        [year, month]
    );
    const { totalIncome, totalExpense } = rows[0];
    return {
        totalIncome: Number(totalIncome),
        totalExpense: Number(totalExpense),
        balance: Number(totalIncome) - Number(totalExpense)
    };
}

module.exports = { findAll, findById, create, update, remove, summaryForMonth };
