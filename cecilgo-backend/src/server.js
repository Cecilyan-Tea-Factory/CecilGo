const env = require('./config/env');
const connectDB = require('./config/db');
const app = require('./app');

async function startServer() {
  try {
    await connectDB();

    const server = app.listen(env.port, () => {
      console.log(
        `[SERVER] CecilGo API running on http://localhost:${env.port} (${env.nodeEnv})`
      );
    });

    const shutdown = (signal) => {
      console.log(`[SERVER] Received ${signal}. Shutting down gracefully...`);
      server.close(() => {
        process.exit(0);
      });
    };

    process.on('SIGINT', () => shutdown('SIGINT'));
    process.on('SIGTERM', () => shutdown('SIGTERM'));
  } catch (error) {
    console.error('[SERVER] Failed to start:', error.message);
    process.exit(1);
  }
}

startServer();
