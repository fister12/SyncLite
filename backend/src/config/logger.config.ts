import * as winston from 'winston';

export const createLogger = () => {
  const logFormat = winston.format.combine(
    winston.format.timestamp({
      format: 'YYYY-MM-DD HH:mm:ss',
    }),
    winston.format.errors({ stack: true }),
    winston.format.json(),
  );

  const developmentFormat = winston.format.combine(
    winston.format.colorize(),
    winston.format.timestamp({
      format: 'YYYY-MM-DD HH:mm:ss',
    }),
    winston.format.printf(({ timestamp, level, message, context, trace }) => {
      return `${timestamp} [${context || 'Application'}] ${level}: ${message}${
        trace ? `\n${trace}` : ''
      }`;
    }),
  );

  const transports = [];

  if (process.env.NODE_ENV === 'production') {
    transports.push(
      new winston.transports.File({
        filename: 'logs/error.log',
        level: 'error',
        format: logFormat,
      }),
      new winston.transports.File({
        filename: 'logs/combined.log',
        format: logFormat,
      }),
    );
  } else {
    transports.push(
      new winston.transports.Console({
        format: developmentFormat,
      }),
    );
  }

  return {
    level: process.env.LOG_LEVEL || 'info',
    format: logFormat,
    transports,
    exceptionHandlers: [
      new winston.transports.Console({
        format: developmentFormat,
      }),
    ],
    rejectionHandlers: [
      new winston.transports.Console({
        format: developmentFormat,
      }),
    ],
  };
};