const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const UserModel = require('../models/user.model');

const SALT_ROUNDS = 10;

function issueToken(user) {
    return jwt.sign(
        { sub: user.id, username: user.username },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );
}

function validateCredentials(body) {
    const errors = [];
    if (!body.username || typeof body.username !== 'string' || body.username.trim().length < 3) {
        errors.push('username must be at least 3 characters');
    }
    if (!body.password || typeof body.password !== 'string' || body.password.length < 6) {
        errors.push('password must be at least 6 characters');
    }
    return errors;
}

async function register(req, res, next) {
    try {
        const errors = validateCredentials(req.body);
        if (errors.length) {
            return res.status(400).json({ success: false, message: errors.join(', ') });
        }

        const username = req.body.username.trim();
        const existing = await UserModel.findByUsername(username);
        if (existing) {
            return res.status(409).json({ success: false, message: 'That username is already taken' });
        }

        const passwordHash = await bcrypt.hash(req.body.password, SALT_ROUNDS);
        const user = await UserModel.create({ username, passwordHash });
        const token = issueToken(user);

        res.status(201).json({
            success: true,
            message: 'Account created',
            token,
            user: { id: user.id, username: user.username }
        });
    } catch (err) {
        next(err);
    }
}

async function login(req, res, next) {
    try {
        const errors = validateCredentials(req.body);
        if (errors.length) {
            return res.status(400).json({ success: false, message: errors.join(', ') });
        }

        const username = req.body.username.trim();
        const user = await UserModel.findByUsername(username);
        if (!user) {
            return res.status(401).json({ success: false, message: 'Invalid username or password' });
        }

        const passwordMatches = await bcrypt.compare(req.body.password, user.passwordHash);
        if (!passwordMatches) {
            return res.status(401).json({ success: false, message: 'Invalid username or password' });
        }

        const token = issueToken(user);
        res.json({
            success: true,
            message: 'Logged in',
            token,
            user: { id: user.id, username: user.username }
        });
    } catch (err) {
        next(err);
    }
}

module.exports = { register, login };
