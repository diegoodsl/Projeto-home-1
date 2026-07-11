/**
 * Camada fina de acesso à API do backend.
 * Usa sempre caminhos relativos (/api/...): em dev o Vite faz proxy,
 * em produção o backend serve o frontend no mesmo domínio.
 */
async function request(path, options = {}) {
  const res = await fetch(`/api${path}`, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new Error(body.erro || `Erro ${res.status}`);
  }
  return res.json();
}

export const api = {
  health: () => request('/health'),
};
