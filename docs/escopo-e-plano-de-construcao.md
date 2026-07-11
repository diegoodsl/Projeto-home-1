# Cofre — Escopo do Projeto e Plano de Construção

## 1. Visão Geral

O **Cofre** é um sistema pessoal de controle doméstico, construído para uso de duas pessoas (casal), cobrindo três módulos principais: **Financeiro**, **Estoque** e **Dieta** — integrados entre si. É uma aplicação web com opção de uso como app no celular via PWA, sem hospedagem própria de agente ou backend local: os dados vivem num banco compartilhado (Supabase), acessível pelos dois usuários simultaneamente.

O projeto já passou por uma fase extensa de planejamento colaborativo, resultando em dois documentos de referência que acompanham este:

- `especificacao-sistema-pessoal.md` — detalhamento funcional completo de cada módulo, regra por regra.
- `schema.sql` — schema técnico do banco de dados (PostgreSQL/Supabase), já cobrindo todos os módulos.

Este documento resume o **escopo total** e organiza a **ordem de construção**.

---

## 2. Escopo Total (resumo por módulo)

### 2.1 Módulo Financeiro
- Residência com dois usuários, cada um com perfil pessoal e papel de membro da casa.
- Metas de contribuição mensal (fixo ou %), com confirmação manual e automática.
- Fontes de renda pessoal (cotas) com saldo acumulado e alocação de gastos.
- Gastos avulsos, fixos recorrentes e parcelados, com cartões de crédito, status de pagamento (pendente/pago/atrasado) e quitação antecipada.
- Projeção de gastos futuros e simulação de gastos hipotéticos.
- Metas de gasto mensal por categoria/pessoa/casa.
- Investimentos com rentabilidade, podendo servir de fonte de resgate.
- Lista de bens desejados + planejador de conquistas com algoritmo de priorização e cenários comparáveis.
- Integração opcional com Open Finance via Pierre.
- Dashboard com composição por categoria e por tipo de gasto (fixo/parcelado/avulso).

### 2.2 Módulo Estoque
- Categorias de estoque gerenciáveis (Alimento, Limpeza, Higiene Pessoal, extensível).
- Itens com quantidade atual, mínima, e unidade de medida.
- Compras registradas em lote, com preço por linha (unitário calculado automaticamente) e alocação de fontes de pagamento.
- Geração automática de gastos financeiros por categoria ao fechar uma compra.
- Alerta de itens abaixo da quantidade mínima.

### 2.3 Módulo Dieta
- Perfil de dieta por usuário, com estrutura de refeições e metas de calorias.
- Templates de refeição com composição padrão (alimentos + quantidade em gramas).
- Planejamento diário pré-preenchido a partir do template, ajustável.
- Débito automático no estoque ao marcar uma refeição como "preparada".
- Acompanhamento de meta vs. real (calorias e quantidade por alimento), por refeição, dia e semana.

### 2.4 Agente de IA Interno (fase futura, fora do MVP)
- Chat nativo do sistema (web + PWA mobile), com escopo de atuação em todos os módulos.
- Caso de uso inicial: leitura de nota fiscal (foto) para montar automaticamente uma compra de estoque.
- Reutiliza a mesma camada de serviços do backend usada pelas rotas da API.

---

## 3. Stack Técnica

- **Frontend + Backend**: Node.js + React (JavaScript em toda a stack).
- **App no celular**: PWA — instalável, sem app nativo separado.
- **Banco de dados**: PostgreSQL via Supabase (free tier), que também resolve autenticação pronta.
- **Hospedagem**: Render (backend/frontend, free tier) + Supabase (banco/auth).
- **Versionamento**: GitHub, com construção via Claude Code (não neste chat).

---

## 4. Arquitetura — Decisão Importante

Toda regra de negócio (criar gasto, registrar compra, marcar refeição como preparada, calcular contribuição automática, etc.) deve viver numa **camada de serviços reutilizável** no backend — não direto nas rotas da API.

```
rotas da API  ─┐
                ├─►  camada de serviços (ex: criarGasto(), registrarCompra())  ─► banco de dados
agente de IA ──┘
```

Isso significa que, quando o agente de IA interno for construído (fase futura), ele **chama as mesmas funções** que a API já usa, em vez de duplicar lógica. Vale a pena programar dessa forma desde o primeiro dia, mesmo antes do agente existir.

---

## 5. Plano de Construção por Fases

### Fase 0 — Setup do projeto
- Criar repositório no GitHub.
- Estruturar o projeto (pastas de backend, frontend, camada de serviços).
- Criar o projeto no Supabase e aplicar o `schema.sql`.
- Configurar deploy inicial no Render (mesmo vazio, pra validar o pipeline cedo).

### Fase 1 — Autenticação e Core
- Login/cadastro via Supabase Auth.
- Criação da residência com os dois usuários vinculados.
- Tela inicial (hub) básica.

### Fase 2 — Financeiro essencial (MVP)
- Membros, metas de contribuição, confirmação de contribuição.
- Fontes de renda (cotas) e alocação de gastos.
- Gastos (avulso/fixo/parcelado), cartões, status de pagamento e quitação.
- Dashboard básico (total do mês, por categoria, por tipo).

### Fase 3 — Estoque
- Categorias e itens.
- Compras em lote com alocação de pagamento.
- Integração automática com Financeiro (gasto gerado por categoria).
- Alerta de itens acabando.

### Fase 4 — Financeiro avançado
- Metas de gasto mensal.
- Investimentos.
- Lista de bens desejados + planejador de conquistas + cenários.

### Fase 5 — Dieta
- Perfis e templates de refeição.
- Planejamento diário e débito automático no estoque.
- Acompanhamento de metas.

### Fase 6 — Integrações opcionais
- Conexão bancária via Pierre (caixa de entrada de transações).

### Fase 7 — Agente de IA interno
- Tela de chat (web + mobile).
- Leitura de nota fiscal e criação automática de compras de estoque.
- Expansão gradual do agente para os demais módulos.

---

## 6. Critérios de "Pronto para Uso" (MVP real)

O sistema já é utilizável no dia a dia ao final da **Fase 3** (Financeiro essencial + Estoque), mesmo sem planejador de bens, investimentos, Pierre, Dieta ou agente. As fases seguintes agregam valor, mas não bloqueiam o uso.

---

## 7. Documentos de Referência

- `especificacao-sistema-pessoal.md` — regras de negócio detalhadas de cada módulo.
- `schema.sql` — schema técnico completo do banco.
- Protótipos visuais HTML (`cofre-mockup-v2.html`, `v3`, `v4`) — referência de direção visual e estrutura de navegação (não precisam ser seguidos ao pé da letra na implementação real).
