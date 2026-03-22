const { validationResult } = require('express-validator');
const HttpError = require('../utils/httpError');

module.exports = function validateMiddleware(req, _res, next) {
  const errors = validationResult(req);

  if (!errors.isEmpty()) {
    return next(new HttpError(422, 'Gönderilen veriler geçersiz.', errors.array()));
  }

  return next();
};
