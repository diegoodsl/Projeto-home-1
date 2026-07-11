import { createApp } from './app.js';
import { config } from './config/env.js';

const app = createApp();

app.listen(config.port, () => {
  console.log(`[cofre-backend] rodando em http://localhost:${config.port} (${config.nodeEnv})`);
});
