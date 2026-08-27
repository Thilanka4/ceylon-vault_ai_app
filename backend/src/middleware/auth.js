const jwt = require('jsonwebtoken');

// Protects a route by requiring a valid "Authorization: Bearer <token>" header.
// On success, attaches { id, username } to req.user for downstream handlers.
function requireAuth(req, res, next) {
    const header = req.headers.authorization || '';
    const [scheme, token] = header.split(' ');

    if (scheme !== 'Bearer' || !token) {
        return res.status(401).json({ success: false, message: 'Missing or invalid Authorization header' });
    }

    try {
        const payload = jwt.verify(token, process.env.JWT_SECRET);
        req.user = { id: payload.sub, username: payload.username };
        next();
    } catch (err) {
        return res.status(401).json({ success: false, message: 'Invalid or expired token' });
    }
}

module.exports = { requireAuth };
