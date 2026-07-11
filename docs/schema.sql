-- =====================================================================
-- COFRE — Schema técnico completo (PostgreSQL / Supabase)
-- Módulos: Core, Financeiro, Estoque, Dieta
-- =====================================================================
-- Ordem de implementação sugerida: Core -> Financeiro (essencial) ->
-- Estoque -> Financeiro (planejador/investimentos/Pierre) -> Dieta.
-- Todas as tabelas já estão aqui para não precisar migrar depois.
-- =====================================================================

create extension if not exists pgcrypto;

-- =====================================================================
-- 0. CORE — residência e usuários
-- =====================================================================

create table households (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  created_at  timestamptz not null default now()
);

-- users.id referencia o auth.users do Supabase (autenticação pronta)
create table users (
  id            uuid primary key,                 -- = auth.users.id
  household_id  uuid not null references households(id) on delete cascade,
  name          text not null,
  email         text not null,
  created_at    timestamptz not null default now()
);

create index idx_users_household on users(household_id);

-- =====================================================================
-- 1. FINANCEIRO
-- =====================================================================

-- 1.1 Contribuição mensal para a casa (histórico de metas)
create type contribution_goal_type as enum ('fixo', 'percentual');

create table member_contributions (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null references users(id) on delete cascade,
  goal_type       contribution_goal_type not null,
  goal_value      numeric(12,2) not null,          -- valor em R$ ou % conforme goal_type
  effective_from  date not null default current_date,
  created_at      timestamptz not null default now()
);

create index idx_member_contributions_user on member_contributions(user_id, effective_from desc);

create type confirmation_source as enum ('manual', 'gasto_da_casa_automatico');

create table contribution_confirmations (
  id                  uuid primary key default gen_random_uuid(),
  user_id             uuid not null references users(id) on delete cascade,
  reference_month     date not null,                -- primeiro dia do mês de referência
  amount              numeric(12,2) not null,
  source              confirmation_source not null default 'manual',
  related_expense_id  uuid,                          -- setado quando source = automático (FK abaixo, criada após 'expenses')
  confirmed_at        timestamptz not null default now()
);

create index idx_contribution_confirmations_user_month on contribution_confirmations(user_id, reference_month);

-- 1.2 Fontes de renda pessoal (cotas)
create table income_sources (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references users(id) on delete cascade,
  name           text not null,                     -- ex: Salário, Vale-Alimentação
  monthly_amount numeric(12,2) not null,
  receive_day    smallint not null check (receive_day between 1 and 31),
  created_at     timestamptz not null default now()
);

create index idx_income_sources_user on income_sources(user_id);

-- crédito mensal efetivamente lançado (permite saldo acumulado real, não só teórico)
create table income_source_credits (
  id                uuid primary key default gen_random_uuid(),
  income_source_id  uuid not null references income_sources(id) on delete cascade,
  reference_month   date not null,
  amount            numeric(12,2) not null,
  credited_at       timestamptz not null default now(),
  unique (income_source_id, reference_month)
);

-- 1.3 Cartões de crédito
create table credit_cards (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references users(id) on delete cascade,
  nickname     text not null,
  bank         text,
  closing_day  smallint not null check (closing_day between 1 and 31),
  due_day      smallint not null check (due_day between 1 and 31),
  created_at   timestamptz not null default now()
);

create index idx_credit_cards_user on credit_cards(user_id);

-- 1.4 Categorias financeiras (gerenciáveis pelo usuário, como as de estoque)
create table categories (
  id            uuid primary key default gen_random_uuid(),
  household_id  uuid not null references households(id) on delete cascade,
  name          text not null,
  created_at    timestamptz not null default now(),
  unique (household_id, name)
);

-- 1.5 Gastos
create type expense_scope as enum ('pessoal', 'casa');
create type expense_type as enum ('avulso', 'fixo_recorrente', 'parcelado');
create type payment_status as enum ('pendente', 'pago', 'atrasado');

create table recurring_expenses (
  id             uuid primary key default gen_random_uuid(),
  household_id   uuid not null references households(id) on delete cascade,
  user_id        uuid references users(id) on delete cascade,   -- null se escopo = casa
  category_id    uuid not null references categories(id),
  scope          expense_scope not null,
  amount         numeric(12,2) not null,
  day_of_month   smallint not null check (day_of_month between 1 and 31),
  active         boolean not null default true,
  created_at     timestamptz not null default now()
);

create table expenses (
  id                    uuid primary key default gen_random_uuid(),
  household_id          uuid not null references households(id) on delete cascade,
  category_id           uuid not null references categories(id),
  paid_by_user_id       uuid not null references users(id),
  scope                 expense_scope not null,
  expense_type          expense_type not null,
  amount                numeric(12,2) not null,
  expense_date          date not null,

  credit_card_id        uuid references credit_cards(id),
  installment_group_id  uuid,                        -- agrupa parcelas de uma mesma compra
  installment_number    smallint,
  total_installments     smallint,

  recurring_expense_id  uuid references recurring_expenses(id),
  stock_purchase_id     uuid,                          -- FK criada após 'stock_purchases'

  is_simulation         boolean not null default false,
  payment_status        payment_status not null default 'pendente',
  paid_at               timestamptz,
  settlement_amount     numeric(12,2),                 -- valor real da "quitação de dívida", quando aplicável

  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create index idx_expenses_household_date on expenses(household_id, expense_date);
create index idx_expenses_installment_group on expenses(installment_group_id);
create index idx_expenses_payment_status on expenses(household_id, payment_status);

alter table contribution_confirmations
  add constraint fk_contribution_confirmations_expense
  foreign key (related_expense_id) references expenses(id) on delete set null;

-- alocação de um gasto entre uma ou mais fontes de renda
create table expense_allocations (
  id                uuid primary key default gen_random_uuid(),
  expense_id        uuid not null references expenses(id) on delete cascade,
  income_source_id  uuid not null references income_sources(id),
  amount            numeric(12,2) not null
);

create index idx_expense_allocations_expense on expense_allocations(expense_id);

-- 1.6 Metas de gasto mensal
create table spending_goals (
  id             uuid primary key default gen_random_uuid(),
  household_id   uuid not null references households(id) on delete cascade,
  user_id        uuid references users(id),           -- null = meta da casa
  category_id    uuid references categories(id),        -- null = meta geral
  reference_month date not null,
  limit_amount   numeric(12,2) not null,
  created_at     timestamptz not null default now()
);

-- 1.7 Investimentos
create table investments (
  id                        uuid primary key default gen_random_uuid(),
  user_id                   uuid not null references users(id) on delete cascade,
  name                      text not null,
  monthly_contribution      numeric(12,2) not null default 0,
  expected_monthly_return   numeric(6,4) not null default 0,   -- ex: 0.0085 = 0,85% a.m.
  priority                  smallint not null default 1,
  redeemable                boolean not null default true,     -- false = intocável (reserva de emergência)
  created_at                timestamptz not null default now()
);

create table investment_movements (
  id             uuid primary key default gen_random_uuid(),
  investment_id  uuid not null references investments(id) on delete cascade,
  type           text not null check (type in ('aporte', 'rendimento', 'resgate')),
  amount         numeric(12,2) not null,
  movement_date  date not null default current_date
);

create index idx_investment_movements_investment on investment_movements(investment_id, movement_date);

-- 1.8 Lista de desejos e planejador de conquistas
create type wish_item_status as enum ('desejado', 'planejado', 'adquirido');

create table wish_items (
  id                 uuid primary key default gen_random_uuid(),
  household_id       uuid not null references households(id) on delete cascade,
  owner_user_id      uuid references users(id),          -- null = compartilhado (casal)
  name               text not null,
  cash_price         numeric(12,2) not null,
  installment_price  numeric(12,2),
  installment_count  smallint,
  priority           smallint not null default 1,
  status             wish_item_status not null default 'desejado',
  created_at         timestamptz not null default now()
);

create table acquisition_budget (
  id              uuid primary key default gen_random_uuid(),
  household_id    uuid not null references households(id) on delete cascade,
  monthly_amount  numeric(12,2) not null,
  effective_from  date not null default current_date,
  created_at      timestamptz not null default now()
);

create table scenarios (
  id              uuid primary key default gen_random_uuid(),
  household_id    uuid not null references households(id) on delete cascade,
  name            text not null,
  monthly_budget  numeric(12,2) not null,
  is_active       boolean not null default false,
  created_at      timestamptz not null default now()
);

create table scenario_allocations (
  id              uuid primary key default gen_random_uuid(),
  scenario_id     uuid not null references scenarios(id) on delete cascade,
  wish_item_id    uuid references wish_items(id) on delete cascade,
  investment_id   uuid references investments(id) on delete cascade,
  priority        smallint not null default 1,
  check (
    (wish_item_id is not null and investment_id is null) or
    (wish_item_id is null and investment_id is not null)
  )
);

-- 1.9 Integração bancária via Pierre (opcional)
create table bank_connections (
  id                   uuid primary key default gen_random_uuid(),
  user_id              uuid not null references users(id) on delete cascade,
  provider             text not null default 'pierre',
  api_key_encrypted    text not null,
  status               text not null default 'ativo' check (status in ('ativo', 'inativo')),
  last_sync_at         timestamptz,
  created_at           timestamptz not null default now()
);

create table staged_imports (
  id                   uuid primary key default gen_random_uuid(),
  bank_connection_id   uuid not null references bank_connections(id) on delete cascade,
  raw_data             jsonb not null,
  status               text not null default 'pendente' check (status in ('pendente', 'confirmado', 'ignorado')),
  matched_expense_id   uuid references expenses(id),
  created_at           timestamptz not null default now()
);

-- =====================================================================
-- 2. ESTOQUE
-- =====================================================================

create table stock_categories (
  id              uuid primary key default gen_random_uuid(),
  household_id    uuid not null references households(id) on delete cascade,
  name            text not null,
  requer_nutricao boolean not null default false,
  created_at      timestamptz not null default now(),
  unique (household_id, name)
);

create type stock_unit as enum ('g', 'kg', 'ml', 'l', 'unidade');

create table stock_items (
  id                 uuid primary key default gen_random_uuid(),
  household_id       uuid not null references households(id) on delete cascade,
  category_id        uuid not null references stock_categories(id),
  name               text not null,
  unit               stock_unit not null,
  current_quantity   numeric(12,3) not null default 0,
  minimum_quantity   numeric(12,3) not null default 0,
  created_at         timestamptz not null default now()
);

create index idx_stock_items_household on stock_items(household_id);
create index idx_stock_items_low_stock on stock_items(household_id) where current_quantity <= minimum_quantity;

create type stock_movement_type as enum ('entrada', 'saida');
create type stock_movement_origin as enum ('compra', 'consumo_dieta', 'ajuste_manual');

create table stock_movements (
  id                uuid primary key default gen_random_uuid(),
  stock_item_id     uuid not null references stock_items(id) on delete cascade,
  type              stock_movement_type not null,
  quantity          numeric(12,3) not null,
  origin            stock_movement_origin not null,
  movement_date     date not null default current_date,
  created_at        timestamptz not null default now()
);

create index idx_stock_movements_item on stock_movements(stock_item_id, movement_date);

create table stock_purchases (
  id             uuid primary key default gen_random_uuid(),
  household_id   uuid not null references households(id) on delete cascade,
  user_id        uuid not null references users(id),
  purchase_date  date not null default current_date,     -- editável no cadastro
  total_amount   numeric(12,2) not null default 0,
  status         text not null default 'aberta' check (status in ('aberta', 'fechada')),
  created_at     timestamptz not null default now()
);

create table stock_purchase_items (
  id                uuid primary key default gen_random_uuid(),
  stock_purchase_id uuid not null references stock_purchases(id) on delete cascade,
  stock_item_id     uuid not null references stock_items(id),
  quantity          numeric(12,3) not null check (quantity > 0),
  line_amount       numeric(12,2) not null,               -- valor total pago naquela linha
  unit_price        numeric(12,4) generated always as (line_amount / quantity) stored
);

create table stock_purchase_allocations (
  id                 uuid primary key default gen_random_uuid(),
  stock_purchase_id  uuid not null references stock_purchases(id) on delete cascade,
  income_source_id   uuid not null references income_sources(id),
  amount             numeric(12,2) not null
);

alter table expenses
  add constraint fk_expenses_stock_purchase
  foreign key (stock_purchase_id) references stock_purchases(id) on delete set null;

-- =====================================================================
-- 3. DIETA
-- =====================================================================

create table diet_profiles (
  id                   uuid primary key default gen_random_uuid(),
  user_id              uuid not null unique references users(id) on delete cascade,
  meals_per_day        smallint not null default 3,
  daily_calorie_goal   numeric(8,2),
  created_at           timestamptz not null default now()
);

create table meal_templates (
  id               uuid primary key default gen_random_uuid(),
  diet_profile_id  uuid not null references diet_profiles(id) on delete cascade,
  name             text not null,                -- ex: Café da manhã
  sort_order       smallint not null default 1,
  calorie_goal     numeric(8,2) not null,
  created_at       timestamptz not null default now()
);

create table meal_template_items (
  id                uuid primary key default gen_random_uuid(),
  meal_template_id  uuid not null references meal_templates(id) on delete cascade,
  stock_item_id     uuid not null references stock_items(id),
  target_quantity_g numeric(8,2) not null
);

create table food_nutrition (
  id                     uuid primary key default gen_random_uuid(),
  stock_item_id          uuid not null unique references stock_items(id) on delete cascade,
  calories               numeric(8,2) not null,
  reference_quantity_g   numeric(8,2) not null default 100
);

create type meal_plan_status as enum ('planejada', 'preparada');

create table meal_plan_entries (
  id                uuid primary key default gen_random_uuid(),
  diet_profile_id   uuid not null references diet_profiles(id) on delete cascade,
  meal_template_id  uuid not null references meal_templates(id),
  entry_date        date not null,
  status            meal_plan_status not null default 'planejada',
  prepared_at       timestamptz,
  created_at        timestamptz not null default now(),
  unique (diet_profile_id, meal_template_id, entry_date)
);

create table meal_plan_entry_items (
  id                    uuid primary key default gen_random_uuid(),
  meal_plan_entry_id    uuid not null references meal_plan_entries(id) on delete cascade,
  stock_item_id         uuid not null references stock_items(id),
  actual_quantity_g     numeric(8,2) not null
);

-- =====================================================================
-- Fim do schema inicial.
-- Próximo passo: camada de serviços no backend (ex: criarGasto(),
-- registrarCompra(), prepararRefeicao()) que encapsula as regras de
-- negócio descritas na especificação — usada tanto pelas rotas da API
-- quanto, futuramente, pelo agente de IA interno.
-- =====================================================================
