// Centralized error handler. Controllers call next(err) on failure; this
// converts any error into the app's standard JSON error envelope.
function errorHandler(err, req, res, next) {
    console.error(`[ERROR] ${req.method} ${req.originalUrl} ->`, err.message);

    const status = err.status || 500;
    res.status(status).json({
        success: false,
        message: err.message || 'Internal server error'
    });
}

function notFoundHandler(req, res) {
    res.status(404).json({
        success: false,
        message: `Route not found: ${req.method} ${req.originalUrl}`
    });
}

module.exports = { errorHandler, notFoundHandler };
