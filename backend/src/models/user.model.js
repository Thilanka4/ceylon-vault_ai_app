const { pool } = require('../config/db');

async function findByUsername(username) {
    const [rows] = await pool.query(
        'SELECT id, username, password_hash AS passwordHash FROM users WHERE username = ?',
        [username]
    );
    return rows[0] || null;
}

async function create({ username, passwordHash }) {
    const [result] = await pool.query(
        'INSERT INTO users (username, password_hash) VALUES (?, ?)',
        [username, passwordHash]
    );
    return { id: result.insertId, username };
}

module.exports = { findByUsername, create };
