const app = require('./app');
const env = require('./config/env');
const { testDbConnection } = require('./config/db');

async function bootstrap() {
  try {
    await testDbConnection();
    app.listen(env.port, () => {
      console.log(`Backend listening on port ${env.port}`);
    });
  } catch (error) {
    console.error('Database connection failed:', error.message);
    process.exit(1);
  }
}

bootstrap();
