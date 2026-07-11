import dotenv from 'dotenv';

dotenv.config();

/**
 * Configuração central de ambiente.
 * Todos os acessos a variáveis de ambiente passam por aqui, para
 * evitar `process.env.X` espalhado pelo código.
 */
export const config = {
  nodeEnv: process.env.NODE_ENV || 'development',
  port: Number(process.env.PORT) || 3001,

  // Supabase — preenchidos quando o projeto no Supabase existir (Fase 0/1).
  supabaseUrl: process.env.SUPABASE_URL || '',
  supabaseAnonKey: process.env.SUPABASE_ANON_KEY || '',
  supabaseServiceRoleKey: process.env.SUPABASE_SERVICE_ROLE_KEY || '',
};

export const isProduction = config.nodeEnv === 'production';
export const isSupabaseConfigured = Boolean(config.supabaseUrl && config.supabaseServiceRoleKey);
