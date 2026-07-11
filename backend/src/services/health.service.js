import { isSupabaseConfigured } from '../config/env.js';

/**
 * Camada de serviços — regra de negócio reutilizável.
 *
 * ARQUITETURA (importante): toda regra de negócio do Cofre vive aqui,
 * NUNCA direto nas rotas. As rotas da API e, no futuro, o agente de IA
 * chamam estas mesmas funções. Ex., nos próximos módulos:
 *   criarGasto(), registrarCompra(), marcarRefeicaoPreparada()...
 *
 * Este serviço de exemplo apenas reporta o estado do sistema, para
 * validar o pipeline (rota -> serviço -> resposta) desde a Fase 0.
 */
export async function obterStatusSistema() {
  return {
    status: 'ok',
    servico: 'cofre-backend',
    timestamp: new Date().toISOString(),
    supabaseConfigurado: isSupabaseConfigured,
  };
}
