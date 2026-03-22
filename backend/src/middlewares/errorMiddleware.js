module.exports = function errorMiddleware(err, _req, res, _next) {
  const statusCode = err.statusCode || 500;

  res.status(statusCode).json({
    message: err.message || 'Sunucu hatası oluştu.',
    details: err.details || null,
  });
};
