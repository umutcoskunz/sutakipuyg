const asyncHandler = require('../utils/asyncHandler');
const HttpError = require('../utils/httpError');
const { verifyToken } = require('../utils/jwt');
const userModel = require('../models/userModel');

module.exports = asyncHandler(async (req, _res, next) => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    throw new HttpError(401, 'Yetkilendirme bilgisi eksik.');
  }

  const token = authHeader.split(' ')[1];
  const payload = verifyToken(token);
  const user = await userModel.findUserById(payload.userId);

  if (!user) {
    throw new HttpError(401, 'Geçersiz oturum.');
  }

  req.user = user;
  next();
});
