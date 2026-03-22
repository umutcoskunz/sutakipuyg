const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const env = require('./config/env');
const authRoutes = require('./routes/authRoutes');
const userRoutes = require('./routes/userRoutes');
const waterRoutes = require('./routes/waterRoutes');
const reminderRoutes = require('./routes/reminderRoutes');
const statsRoutes = require('./routes/statsRoutes');
const errorMiddleware = require('./middlewares/errorMiddleware');

const app = express();

app.use(
  cors({
    origin: env.clientUrl === '*' ? true : env.clientUrl,
    credentials: true,
  }),
);
app.use(helmet());
app.use(morgan('dev'));
app.use(express.json());

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok' });
});

app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/water', waterRoutes);
app.use('/api/reminders', reminderRoutes);
app.use('/api/stats', statsRoutes);

app.use(errorMiddleware);

module.exports = app;
