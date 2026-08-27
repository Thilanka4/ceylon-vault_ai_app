require('dotenv').config();
const app = require('./app');
const { checkConnection } = require('./config/db');

const PORT = process.env.PORT || 3000;

app.listen(PORT, async () => {
    console.log(`Ceylon Vault API listening on http://localhost:${PORT}`);

    try {
        await checkConnection();
        console.log('MySQL connection OK');
    } catch (err) {
        console.warn(
            'Could not connect to MySQL yet - the server is still running, but DB-backed ' +
            'routes will fail until the database is reachable. Check your .env settings.'
        );
        console.warn(`  Reason: ${err.message}`);
    }
});
