import { Router } from 'express';
import healthRoutes from './health.routes.js';

/**
 * Roteador raiz da API. Cada módulo (financeiro, estoque, dieta)
 * registrará seu próprio router aqui conforme as fases avançarem.
 */
const api = Router();

api.use(healthRoutes);
// api.use('/financeiro', financeiroRoutes);   // Fase 2
// api.use('/estoque', estoqueRoutes);         // Fase 3
// api.use('/dieta', dietaRoutes);             // Fase 5

export default api;
