import { Router } from 'express';
import { obterStatusSistema } from '../services/health.service.js';

/**
 * Rotas de health. As rotas são "finas": só traduzem HTTP <-> serviço.
 * Nenhuma regra de negócio aqui.
 */
const router = Router();

router.get('/health', async (req, res, next) => {
  try {
    const status = await obterStatusSistema();
    res.json(status);
  } catch (err) {
    next(err);
  }
});

export default router;
