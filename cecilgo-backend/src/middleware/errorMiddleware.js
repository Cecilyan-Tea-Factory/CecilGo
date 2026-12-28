const env = require('../config/env');

class AppError extends Error {
  constructor(message, statusCode = 500, code = 'INTERNAL_ERROR', details = null) {
    super(message);
    this.statusCode = statusCode;
    this.code = code;
    this.details = details;
    this.isOperational = true;
  }
}

function notFoundHandler(req, res) {
  res.status(404).json({
    success: false,
    code: 'NOT_FOUND',
    message: `Route not found: ${req.method} ${req.originalUrl}`,
  });
}

// eslint-disable-next-line no-unused-vars
function errorHandler(err, req, res, next) {
  // Handle malformed JSON body
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    return res.status(400).json({
      success: false,
      code: 'INVALID_JSON',
      message: 'Malformed JSON request body.',
    });
  }

  // Handle MongoDB duplicate key error
  if (err && err.code === 11000) {
    const field = Object.keys(err.keyPattern || {})[0] || 'field';
    return res.status(409).json({
      success: false,
      code: 'DUPLICATE_VALUE',
      message: `An account with this ${field} already exists.`,
      field,
    });
  }

  // Handle Mongoose validation error
  if (err && err.name === 'ValidationError') {
    const errors = Object.values(err.errors).map((e) => e.message);
    return res.status(400).json({
      success: false,
      code: 'VALIDATION_ERROR',
      message: errors[0] || 'Validation failed.',
      details: errors,
    });
  }

  const statusCode = err.statusCode || 500;
  const response = {
    success: false,
    code: err.code || 'INTERNAL_ERROR',
    message: err.isOperational
      ? err.message
      : 'Something went wrong on the server.',
  };

  if (err.details) {
    response.details = err.details;
  }

  if (env.isDev && !err.isOperational) {
    response.debug = err.message;
  }

  if (statusCode >= 500) {
    console.error('[ERROR]', err);
  }

  return res.status(statusCode).json(response);
}

module.exports = {
  AppError,
  notFoundHandler,
  errorHandler,
};
