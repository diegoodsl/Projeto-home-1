# Cofre

Sistema pessoal de controle doméstico para uso de um casal, cobrindo três
módulos integrados: **Financeiro**, **Estoque** e **Dieta**. Aplicação web
com uso no celular via PWA.

> Documentação de escopo e plano de fases: [`docs/escopo-e-plano-de-construcao.md`](docs/escopo-e-plano-de-construcao.md)

## Stack

- **Backend**: Node.js + Express (`backend/`)
- **Frontend**: React + Vite (`frontend/`)
- **Banco / Auth**: PostgreSQL via Supabase
- **Deploy**: Render (um único web service — ver `render.yaml`)

## Arquitetura

Toda regra de negócio vive numa **camada de serviços** reutilizável
(`backend/src/services/`), nunca nas rotas. As rotas da API — e, no futuro,
o agente de IA — chamam essas mesmas funções.

```
rotas da API  ─┐
                ├─►  camada de serviços  ─►  Supabase
agente de IA ──┘
```

## Estrutura

```
backend/
  src/
    config/      # configuração de ambiente
    db/          # cliente Supabase
    routes/      # rotas HTTP finas (traduzem HTTP <-> serviço)
    services/    # REGRA DE NEGÓCIO reutilizável
    app.js       # montagem do Express
    index.js     # entrypoint
frontend/
  src/
    lib/         # acesso à API
    App.jsx
    main.jsx
docs/            # escopo, especificação e schema
render.yaml      # blueprint de deploy
```

## Rodando localmente

Requisitos: Node.js >= 20.

```bash
# 1. instalar dependências (usa npm workspaces)
npm install

# 2. configurar o ambiente do backend
cp backend/.env.example backend/.env
#    (preencher as chaves do Supabase quando existirem)

# 3a. rodar backend e frontend juntos
npm run dev

# 3b. ou separados, em dois terminais
npm run dev:backend   # http://localhost:3001
npm run dev:frontend  # http://localhost:5173
```

O frontend em dev roda na porta **5173** e faz proxy de `/api` para o
backend na **3001**. Abra http://localhost:5173.

## Build de produção

```bash
npm run build   # gera frontend/dist
npm start       # backend serve API + frontend no mesmo domínio
```

## Deploy no Render

O `render.yaml` descreve um único web service. No painel do Render:
"New > Blueprint", aponte para este repositório e preencha as variáveis
`SUPABASE_*`. O health check aponta para `/api/health`.
