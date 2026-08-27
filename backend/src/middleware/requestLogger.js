const morgan = require('morgan');

// Simple dev-friendly request logging, matches the interceptor-based logging
// approach described in the project proposal for centralized diagnostics.
module.exports = morgan('dev');
