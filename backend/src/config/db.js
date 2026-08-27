const mysql = require('mysql2/promise');
require('dotenv').config();

// A pooled connection is created lazily - this module can be required (and the
// server can boot) even before a MySQL instance is reachable. Actual
// connection attempts only happen when a query runs.
const pool = mysql.createPool({
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT) || 3306,
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'ceylon_vault',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    dateStrings: true
});

async function checkConnection() {
    const connection = await pool.getConnection();
    await connection.ping();
    connection.release();
}

module.exports = { pool, checkConnection };
