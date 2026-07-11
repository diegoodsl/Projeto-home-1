import { useEffect, useState } from 'react';
import { api } from './lib/api.js';

const FASES = [
  ['Fase 0', 'Setup do projeto', 'atual'],
  ['Fase 1', 'Autenticação e core'],
  ['Fase 2', 'Financeiro essencial (MVP)'],
  ['Fase 3', 'Estoque'],
  ['Fase 4', 'Financeiro avançado'],
  ['Fase 5', 'Dieta'],
  ['Fase 6', 'Integrações (Pierre)'],
  ['Fase 7', 'Agente de IA interno'],
];

export default function App() {
  const [health, setHealth] = useState(null);
  const [erro, setErro] = useState(null);

  useEffect(() => {
    api
      .health()
      .then(setHealth)
      .catch((e) => setErro(e.message));
  }, []);

  let dotClass = 'off';
  let label = 'Conectando ao backend…';
  if (erro) {
    dotClass = 'err';
    label = `Backend indisponível: ${erro}`;
  } else if (health) {
    dotClass = 'ok';
    label = `Backend online (${health.servico})`;
  }

  return (
    <div className="app">
      <div className="brand">
        <span className="logo">🔒</span>
        <h1>Cofre</h1>
      </div>
      <p className="subtitle">Controle doméstico — financeiro, estoque e dieta.</p>

      <div className="card">
        <h2>Status do sistema</h2>
        <div className="status-row">
          <span className={`dot ${dotClass}`} />
          <span>{label}</span>
        </div>
        {health && (
          <div className="meta">
            Supabase: {health.supabaseConfigurado ? 'configurado' : 'ainda não configurado'}
            <br />
            {health.timestamp}
          </div>
        )}
      </div>

      <div className="card">
        <h2>Plano de construção</h2>
        <ul className="phase-list">
          {FASES.map(([fase, nome, estado]) => (
            <li key={fase}>
              <span className="phase-tag">{fase}</span>
              <span>{nome}</span>
              {estado === 'atual' && <span className="dot ok" style={{ marginLeft: 'auto' }} />}
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
}
