const winston = require('winston');
const fs = require('fs');
const path = require('path');
 
// Force using /var/log/webapp directory
const logDirectory = process.env.LOG_DIR || '/var/log/webapp';
 
// Ensure log directory exists with proper permissions
if (!fs.existsSync(logDirectory)) {
  try {
    fs.mkdirSync(logDirectory, { recursive: true });
    fs.chmodSync(logDirectory, 0o755);
  } catch (error) {
    console.error('Could not create log directory:', error);
  }
}
 
// Application logger (info, warn, debug)
const appLogger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.printf(({ timestamp, level, message, ...metadata }) => {
      return `${timestamp} [${level}]: ${message} ${
        Object.keys(metadata).length ? JSON.stringify(metadata) : ''
      }`;
    })
  ),
  transports: [
    new winston.transports.Console({ level: 'info' }), // Console for app logs
    new winston.transports.File({
      filename: path.join(logDirectory, 'application.log'),
      level: 'info',
      format: winston.format.combine(
        winston.format((info) => (info.level !== 'error' ? info : false))(), // Exclude error-level logs
        winston.format.timestamp(),
        winston.format.printf(({ timestamp, level, message }) => `${timestamp} [${level}]: ${message}`)
      )
    })
  ]
});
 
// Error logger (error only)
const errorLogger = winston.createLogger({
  level: 'error',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.printf(({ timestamp, level, message, ...metadata }) => {
      return `${timestamp} [${level}]: ${message} ${
        Object.keys(metadata).length ? JSON.stringify(metadata) : ''
      }`;
    })
  ),
  transports: [
    new winston.transports.Console({ level: 'error' }), // Console for error logs
    new winston.transports.File({
      filename: path.join(logDirectory, 'error.log'),
      level: 'error'
    })
  ]
});
 
// Wrapper methods for logging
function logRequest(req, res, route, startTime) {
  const responseTime = Date.now() - startTime;
  appLogger.info(`Successfully processed ${route} request`, {
    method: req.method,
    path: req.path,
    statusCode: res.statusCode,
    responseTime: `${responseTime}ms`,
    timestamp: new Date().toISOString()
  });
}
 
function logError(error, route) {
  // Log exclusively to error.log
  errorLogger.error(`Failed to process ${route} request due to an error`, {
    message: error.message,
    stack: error.stack,
    timestamp: new Date().toISOString()
  });
}
 
// Combined logger for backward compatibility
const logger = {
  info: (message, meta) => appLogger.info(message, meta),
  warn: (message, meta) => appLogger.warn(message, meta),
  debug: (message, meta) => appLogger.debug(message, meta),
  error: (message, meta) => errorLogger.error(message, meta) // Route errors exclusively to errorLogger
};
 
module.exports = {
  logger,
  logRequest,
  logError
};