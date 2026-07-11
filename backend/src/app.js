import express from 'express';
import cors from 'cors';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { existsSync } from 'node:fs';
import api from './routes/index.js';
import { isProduction } from './config/env.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

export function createApp() {
  const app = express();

  app.use(cors());
  app.use(express.json());

  // API sob /api
  app.use('/api', api);

  // Em produção, o mesmo serviço serve o build do React (frontend/dist).
  // Isso mantém tudo num único web service no Render (free tier).
  const frontendDist = path.resolve(__dirname, '../../frontend/dist');
  if (isProduction && existsSync(frontendDist)) {
    app.use(express.static(frontendDist));
    // SPA fallback: qualquer rota não-API devolve o index.html.
    app.get('*', (req, res, next) => {
      if (req.path.startsWith('/api')) return next();
      res.sendFile(path.join(frontendDist, 'index.html'));
    });
  }

  // 404 para rotas de API não encontradas
  app.use('/api', (req, res) => {
    res.status(404).json({ erro: 'Rota não encontrada' });
  });

  // Handler de erro central
  app.use((err, req, res, next) => {
    console.error(err);
    res.status(err.status || 500).json({
      erro: err.message || 'Erro interno do servidor',
    });
  });

  return app;
}
