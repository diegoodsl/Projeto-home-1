import { createClient } from '@supabase/supabase-js';
import { config, isSupabaseConfigured } from '../config/env.js';

/**
 * Cliente Supabase (lazy / singleton).
 *
 * Usa a service role key: o backend é confiável e aplica as regras de
 * negócio na camada de serviços. Enquanto o projeto Supabase ainda não
 * existir, `getSupabase()` lança um erro claro em vez de falhar silencioso.
 */
let client = null;

export function getSupabase() {
  if (!isSupabaseConfigured) {
    throw new Error(
      'Supabase não configurado. Defina SUPABASE_URL e SUPABASE_SERVICE_ROLE_KEY no .env.'
    );
  }
  if (!client) {
    client = createClient(config.supabaseUrl, config.supabaseServiceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
  }
  return client;
}
