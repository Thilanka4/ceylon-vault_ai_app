const { pool } = require('../config/db');

async function findAll() {
    const [rows] = await pool.query(
        'SELECT id, name, icon_name AS iconName, is_expense AS isExpense FROM categories ORDER BY name'
    );
    return rows;
}

async function findByName(name) {
    const [rows] = await pool.query(
        'SELECT id, name, icon_name AS iconName, is_expense AS isExpense FROM categories WHERE name = ? LIMIT 1',
        [name]
    );
    return rows[0] || null;
}

module.exports = { findAll, findByName };
