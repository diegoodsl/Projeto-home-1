# Especificação do Sistema Pessoal de Controle Doméstico

## 1. Visão Geral

Sistema web pessoal (com opção de uso como app no celular via PWA), construído para uso doméstico entre dois usuários (casal), cobrindo múltiplos módulos:

1. **Controle Financeiro** (módulo inicial, detalhado nesta especificação)
2. **Controle de Estoque** — unifica dispensa, produtos de limpeza e higiene pessoal num único módulo (decisão tomada em 05/07/2026: inicialmente pensados como módulos separados, mas fazem mais sentido como um só, já que ambos são, no fundo, controle de estoque doméstico)
3. Controle de dieta

Os módulos 2 e 3 ainda serão especificados em detalhe nas próximas rodadas de planejamento. Este documento consolida o que já foi definido para o **Módulo Financeiro**.

---

## 2. Stack Técnica

- **Frontend + Backend**: Node.js + React (JavaScript em toda a stack, mais simples de manter sozinho).
- **App no celular**: PWA (Progressive Web App) — instalável na tela do celular, sem necessidade de app nativo separado.
- **Banco de dados**: PostgreSQL.
- **Hospedagem recomendada** (gratuita):
  - Backend/frontend: **Render** (free tier — o app "dorme" após inatividade, aceitável para uso pessoal).
  - Banco de dados + autenticação: **Supabase** (free tier — 500MB, autenticação pronta, evita construir login do zero).
- **Ambiente de desenvolvimento**: construção conjunta (Claude + usuário), possivelmente utilizando o Replit como editor/ambiente de trabalho, com deploy final fora do Replit (já que a hospedagem gratuita do Replit foi descontinuada em 2026).
- Código versionado no GitHub.

---

## 3. Módulo Financeiro — Funcionalidades

### 3.1 Estrutura da Residência e Usuários

- Cadastro de uma **residência** (household), com dois usuários (perfis pessoais) vinculados a ela.
- Cada usuário tem login próprio e um **perfil pessoal**, mas também é tratado como **membro da residência** para fins de custos compartilhados.
- **Privacidade**: transparência total entre os membros — cada um vê os gastos pessoais e da casa do outro, sem restrição de visibilidade.

### 3.2 Contribuição Mensal para a Casa

- Cada membro define uma **meta de contribuição mensal** para os custos da casa — pode ser valor fixo ou percentual, editável a qualquer momento (não é travado).
- O sistema **não calcula rateio automático travado** — ele apenas indica quanto cada um deveria contribuir, e cada membro confirma quanto efetivamente contribuiu no mês (status: em dia / pendente / parcial).
- **Regra automática**: quando um gasto é marcado como "da casa" e pago integralmente por um membro, o sistema gera automaticamente uma confirmação de contribuição equivalente para essa pessoa (evita lançamento duplicado).

### 3.3 Fontes de Renda Pessoal (Cotas)

- Cada usuário pode cadastrar múltiplas **fontes de renda** (ex: Salário, Vale-Alimentação, Vale-Refeição), cada uma com valor mensal e dia de recebimento.
- Cada fonte funciona como uma **"conta" própria**: crédito mensal automático menos os gastos alocados nela.
- **Saldo acumula** de um mês para o outro (não zera).
- Um gasto pode ser **dividido entre múltiplas fontes** (ex: parte do vale-alimentação + parte do salário).

### 3.4 Gastos

Cada gasto tem os seguintes atributos:
- Valor, categoria, data, quem pagou.
- Escopo: **pessoal** ou **da casa**.
- Tipo (`expense_type`): **avulso**, **fixo recorrente**, ou **parcelado** — cada um identificado visualmente por uma tag/ícone diferente.
- Alocação de origem: uma ou mais fontes de renda (ver 3.3).

### 3.5 Gastos Recorrentes

- Cadastro único (ex: "Aluguel — R$1.800 — todo dia 5") que gera automaticamente o lançamento todo mês.
- Podem ter escopo pessoal ou da casa.

### 3.6 Cartões de Crédito

- Cadastro de múltiplos cartões: apelido, banco/bandeira, dia de fechamento da fatura, dia de vencimento.
- Cada gasto parcelado é vinculado a um cartão específico, permitindo ver o total comprometido por cartão/mês.

### 3.7 Compras Parceladas

- Ao lançar uma compra parcelada, o usuário informa o **valor total e o número de parcelas** (ou valor de cada parcela diretamente).
- O sistema gera automaticamente os lançamentos futuros, agrupados por um identificador comum (ex: "3/10").
- Parcelamentos podem ter **juros** (valor parcelado total ≠ valor à vista); o sistema calcula e exibe o custo do parcelamento (diferença entre total parcelado e à vista).

**Status de pagamento e quitação:**
- Cada parcela (e cada conta fixa/recorrente) tem um `status_pagamento`: **pendente**, **pago** ou **atrasado** (passou do vencimento e segue pendente).
- Na lista de "Faturas & Contas em aberto", é possível **filtrar por tipo** (conta fixa vs. fatura de cartão) e por **responsável** (você / esposa / da casa).
- **Marcar como pago**: ação padrão, granular — afeta apenas aquela parcela específica; as demais do grupo permanecem pendentes, cada uma no seu mês.
- **Quitar dívida**: ação disponível em qualquer parcela de um grupo parcelado — quita todas as parcelas restantes (atual + futuras) de uma vez. Como a quitação antecipada pode ter valor diferente da soma das parcelas de face (desconto ou ajuste do banco), o usuário **digita manualmente o valor real cobrado na quitação** em vez do sistema apenas somar as parcelas restantes automaticamente.
- Quando uma conta da casa é marcada como paga, isso continua acionando a regra de confirmação automática de contribuição (ver seção 3.2).

### 3.8 Projeção de Gastos Futuros

- Visão dos próximos meses baseada em dados **reais já lançados**: gastos fixos recorrentes + parcelas em andamento.
- Permite visualizar o comprometimento financeiro dos próximos meses antes que eles aconteçam.

### 3.9 Simulação de Gastos Hipotéticos

- "Modo rascunho": permite adicionar gastos hipotéticos (não reais) para ver o impacto nos meses futuros, sem afetar os dados reais.
- Separado dos dados reais por uma flag própria.

### 3.10 Metas de Gastos Mensais

- Definição de metas de limite de gasto, por categoria ou geral, por pessoa ou pela casa.
- O dashboard compara gasto real vs. meta e alerta quando está próximo de estourar.

### 3.11 Investimentos

- Cadastro de investimentos: nome, valor de aporte mensal, rentabilidade esperada, prioridade.
- Cada investimento pode ser marcado como:
  - **Disponível como fonte de resgate** para o planejador de bens (ver 3.12), ou
  - **Intocável** (ex: reserva de emergência, que o algoritmo nunca deve sacar).
- Cresce mês a mês pela rentabilidade definida, competindo pelo mesmo orçamento mensal que os bens desejados (ver 3.12).

### 3.12 Lista de Bens Desejados e Planejador de Conquistas

**Cadastro de cada bem (`wish_items`):**
- Nome do bem
- Dono: individual ou compartilhado (casal)
- Valor à vista
- Valor parcelado + número de parcelas (informados de forma independente, permitindo detectar juros)
- Nível de prioridade
- Status: desejado / planejado / adquirido

**Orçamento dedicado:**
- Valor mensal **fixo, definido manualmente** pelo usuário, destinado à conquista dos bens da lista (com histórico de alterações).

**Algoritmo do planejador — lógica de montagem do plano:**
1. Ordena os bens por prioridade (mais alta primeiro).
2. Para cada bem, calcula a parcela mensal e busca o mês mais cedo possível em que caiba no orçamento disponível, considerando o que já está comprometido.
3. Bens de prioridade mais baixa preenchem automaticamente qualquer espaço de orçamento que sobre nos mesmos meses — os bens não esperam necessariamente a fila terminar (aproveitamento de sobra).
4. Resultado: cronograma mês a mês mostrando quais bens estão sendo pagos, quando cada um é quitado, e a previsão de conclusão da lista completa.

**Comparação de estratégias por bem:**
Para cada bem, o algoritmo compara até 3 estratégias e sugere/escolhe a de menor custo total:
- Parcelar diretamente do orçamento mensal.
- Acumular em investimento até juntar o valor à vista (aproveitando a rentabilidade) e comprar sem juros.
- Híbrido: resgatar parte do investimento acumulado + parcelar o restante.

**Cenários (simulação de planos diferentes):**
- O usuário pode criar múltiplos **cenários** (ex: "Foco em conquistar bens rápido" vs. "Foco em crescer patrimônio"), cada um com seu próprio orçamento e prioridades atribuídas aos bens/investimentos.
- Apenas um cenário fica marcado como **ativo** (guia o dia a dia); os demais ficam salvos para comparação lado a lado (prazo final, custo total, valor investido ao final).
- O cronograma **não é salvo no banco** — é recalculado sob demanda a partir dos dados do cenário, sempre refletindo o estado mais atual.

### 3.13 Integração Bancária via Pierre (Open Finance) — Opcional

- Funcionalidade **100% opcional, ativada por usuário**: o sistema funciona integralmente sem ela; quem preferir lançar tudo manualmente nunca precisa vê-la.
- O usuário conecta suas contas bancárias no app **Pierre** (pierre.finance — Open Finance, CloudWalk) por conta própria, gera uma **API Key** pessoal e cola no "Cofre", em configurações pessoais.
- O backend consulta periodicamente a API do Pierre e traz as transações para uma **caixa de entrada** (`staged_imports`), separada dos lançamentos reais.
- Nada entra automaticamente como gasto confirmado: para cada item importado, o usuário define categoria, escopo (pessoal/casa), fonte de renda e cartão (se aplicável) — só então ele vira um `expense` de verdade, reaproveitando toda a lógica já existente (parcelamento, recorrência, etc.).
- Cada membro pode conectar (ou não) suas próprias contas, de forma independente do outro.
- Observação de custo: o uso da API do Pierre depende do plano do usuário no Pierre (grátis para 1 banco; planos pagos para múltiplos bancos) — custo e gestão da conta Pierre ficam a cargo de cada usuário, fora do escopo do "Cofre".

### 3.14 Dashboard — Composição do Gasto por Tipo

- Além da visão por **categoria** (Mercado, Contas fixas, etc.), o dashboard da Visão Geral também apresenta uma quebra por **tipo de gasto** (`expense_type`, ver seção 3.4):
  - **Dívidas fixas** (gastos recorrentes)
  - **Parcelas** (compras parceladas em andamento no mês)
  - **Demais contas** (gastos avulsos)
- Essa visão ajuda a diferenciar, dentro do total gasto do mês, o quanto é compromisso fixo/recorrente, o quanto é parcelamento em andamento, e o quanto é gasto pontual — complementando (não substituindo) a quebra por categoria já existente.

---

## 4. Módulo de Estoque — Funcionalidades

Unifica dispensa, produtos de limpeza e higiene pessoal num único controle de estoque doméstico.

### 4.1 Itens e Categorias de Estoque

- Todo o controle — alimentos, produtos de limpeza, produtos de higiene pessoal e qualquer outro tipo que surgir — vive dentro de um **único módulo de Estoque**.
- `stock_categories`: lista de categorias **gerenciável pelo usuário** (não fixa) — nome da categoria e uma flag `requer_nutricao` (indica se itens dessa categoria precisam de informação nutricional, ver seção 5.3). Categorias iniciais (seed): **Alimento** (`requer_nutricao = true`), **Limpeza** (`false`), **Higiene Pessoal** (`false`) — novas categorias podem ser criadas livremente conforme novos tipos de produto forem sendo adquiridos.
- `stock_items`: nome, `categoria_id` (referência a `stock_categories`), unidade de medida (g, kg, ml, l, ou unidade), quantidade atual, **quantidade mínima** (limite que dispara o aviso de "acabando").

### 4.2 Movimentações de Estoque

- `stock_movements`: histórico de entradas (compra/reposição) e saídas (consumo), sempre com data e origem (compra manual, consumo do módulo de dieta, ajuste manual) — garante rastreabilidade em vez de só um número solto.

### 4.3 Alerta de Estoque Baixo

- Quando `quantidade atual ≤ quantidade mínima`, o item aparece automaticamente na lista de **"itens acabando"** (já prevista no hub da tela Início).

### 4.4 Compras de Estoque (lote)

Em vez de cada item entrar isoladamente, a entrada de itens no estoque é organizada em **compras**:

1. Uma **compra** é aberta com data (preenchida automaticamente com o momento atual, mas **editável** no cadastro) e usuário responsável.
2. Dentro da compra, quantos itens forem necessários são adicionados: nome, categoria, quantidade, e o **valor total pago naquela linha**.
3. **Regra de preço unitário**: o valor pago em cada linha é sempre o total daquela entrada específica — o preço unitário é sempre `valor pago ÷ quantidade`. Isso vale tanto se o usuário lançar "3 sacos de feijão" numa linha só (dividindo o total por 3), quanto se lançar 3 linhas separadas de 1 saco cada (cada uma já com seu próprio valor, sem divisão).
4. Ao **fechar a compra**, o usuário define a(s) **fonte(s) de pagamento** (uma ou mais `income_sources`) para o valor total — reaproveitando a mesma lógica de alocação já usada no módulo financeiro (seção 3.3).
5. Cada item da compra gera a entrada correspondente em `stock_movements`, creditando a quantidade no estoque.

**Integração automática com o Financeiro:**
- Ao fechar uma compra, o sistema gera automaticamente **um gasto por categoria presente na compra** (ex: se a compra tiver itens de Mercado e de Limpeza, geram-se 2 `expenses` — um por categoria), cada um com sua fatia proporcional do valor e das fontes de pagamento alocadas.
- Esses gastos aparecem normalmente no dashboard financeiro, contam para metas de gasto por categoria, etc. — sem lançamento duplicado manual.

### 4.5 Agente de IA — Assistente Interno (fase futura)

- Diferente de uma API externa, o agente é **nativo do sistema**: uma tela de **chat**, disponível tanto na versão web quanto no PWA mobile.
- Escopo amplo: a ideia é que o agente possa **atuar em todos os módulos** (não só estoque) — ex: lançar um gasto no financeiro a partir de uma conversa, marcar uma refeição como preparada, registrar uma compra inteira.
- Caso de uso inicial: o usuário envia a **foto de uma nota fiscal** no chat; o agente faz OCR/extração dos itens, quantidades e valores, monta automaticamente uma **compra de estoque** (seguindo a regra de preço unitário da seção 4.4) e confirma com o usuário antes de gravar (ex: "Identifiquei 3kg de feijão por R$45 — confirma?").
- Por rodar dentro do próprio sistema, o agente reaproveita as mesmas funções internas de gravação — não depende de uma API pública exposta externamente, simplificando a superfície de segurança.
- Fica marcado como **fase futura**, fora do escopo do MVP inicial.

---

## 5. Módulo de Dieta — Funcionalidades

Planejamento de consumo diário/semanal por peso (gramas), com cálculo automático de calorias e integração direta com o Módulo de Estoque.

### 5.1 Perfil de Dieta por Usuário

- `diet_profiles`: individual por usuário — define quantas refeições por dia (ex: 3) e, opcionalmente, uma meta calórica total do dia.

### 5.2 Templates de Refeição (padrão da pessoa)

- `meal_templates`: para cada refeição do perfil (ex: "Café da manhã", "Almoço", "Jantar"), define uma **meta de calorias** da refeição.
- `meal_template_items`: liga o template aos alimentos do estoque, com a **quantidade-meta** de cada um (ex: "meta: 150g de arroz nesta refeição").

### 5.3 Informação Nutricional dos Alimentos

- `food_nutrition`: vinculado a um `stock_item` marcado como alimento, com **calorias por quantidade de referência** (ex: "120 kcal a cada 100g de arroz"). O sistema usa essa referência para calcular calorias de qualquer quantidade planejada ou real.

### 5.4 Planejamento Diário

- `meal_plan_entries`: a instância real de uma refeição num dia específico do calendário. É **pré-preenchida automaticamente** a partir do template correspondente (o usuário só ajusta exceções pontuais, ex: trocar o frango por peixe numa quinta).
- `meal_plan_entry_items`: alimentos e quantidades reais daquela instância (podem divergir do template, quando ajustadas).
- Cada `meal_plan_entry` tem um **`status`**: `planejada` ou `preparada` (com data/hora de quando foi marcada).

### 5.5 Integração com Estoque (débito automático)

- O débito no estoque **só acontece quando a refeição é marcada como "preparada"** — nunca no momento do planejamento.
- Ao marcar como preparada, o sistema gera as saídas correspondentes em `stock_movements` para cada alimento envolvido, debitando a quantidade real do estoque.
- Se um alimento não tiver estoque suficiente no momento da confirmação, o sistema avisa (ex: "faltam 50g de frango").

### 5.6 Acompanhamento de Metas (meta vs. real)

Para cada refeição marcada como preparada, o sistema calcula automaticamente:
- **Calorias reais** (soma de quantidade real × calorias/grama de cada alimento) vs. **meta de calorias** do template → status: dentro da meta / acima / abaixo.
- Por alimento: **quantidade real** vs. **quantidade-meta** → mostra se comeu mais ou menos do que o planejado.
- Visão agregada por **dia** e por **semana**, comparando sempre planejado vs. realizado.

---

## 6. Modelo de Dados (Schema Conceitual)

```
households
users
member_contributions        (meta mensal por usuário)
contribution_confirmations  (confirmações reais, incl. automáticas)
income_sources              (fontes de renda por usuário)
expense_allocations          (liga gasto -> uma ou mais fontes de renda)
credit_cards                (cartões por usuário)
categories
expenses                    (valor, categoria, data, pagador, escopo, expense_type,
                              credit_card_id, installment_group_id, installment_number,
                              total_installments, is_simulation, status_pagamento)
recurring_expenses          (regra geradora de despesas fixas)
spending_goals              (metas de gasto por categoria/pessoa/casa)
investments                 (nome, aporte mensal, rentabilidade, prioridade, resgatável?)
wish_items                  (bem, dono, valor à vista, valor parcelado, parcelas, prioridade, status)
acquisition_budget          (orçamento mensal dedicado aos bens, com histórico)
scenarios                   (nome, orçamento considerado, ativo?)
scenario_allocations        (liga cenário -> bens/investimentos com prioridade específica)
bank_connections            (user_id, provider="pierre", api_key_encrypted, status, last_sync_at)
staged_imports               (bank_connection_id, dados brutos da transação, status: pendente/confirmado/ignorado)

stock_categories              (nome, requer_nutricao)
stock_items                  (nome, categoria_id, unidade, quantidade_atual, quantidade_minima)
stock_movements              (stock_item_id, tipo entrada/saída, quantidade, data, origem)
stock_purchases              (data, usuário, valor_total, status: aberta/fechada)
stock_purchase_items         (stock_purchase_id, stock_item_id, quantidade, valor_pago_linha)
stock_purchase_allocations   (stock_purchase_id -> uma ou mais income_sources, valor alocado)

diet_profiles                (user_id, nº refeições/dia, meta calórica total opcional)
meal_templates                (diet_profile_id, nome da refeição, ordem, meta de calorias)
meal_template_items           (meal_template_id, stock_item_id, quantidade_meta_g)
food_nutrition                (stock_item_id, calorias, quantidade_referencia_g)
meal_plan_entries             (diet_profile_id, meal_template_id, data, status: planejada/preparada)
meal_plan_entry_items         (meal_plan_entry_id, stock_item_id, quantidade_real_g)
```

---

## 7. Pontos em Aberto / Próxima Fase (não bloqueiam o MVP)

- Alertas de vencimento de despesas fixas e de contribuição pendente.
- Relatórios/gráficos detalhados do dashboard (a definir: quais visualizações específicas).
- Categorias padrão sugeridas pelo sistema (financeiro e estoque).
- Refinamento fino do algoritmo do planejador de conquistas (ex: tratamento de casos-limite, testes com cenários reais).
- Módulo de Limpeza & Higiene confirmado como parte do Módulo de Estoque (não é mais um módulo separado).
- Regras de reposição de estoque (ex: sugestão automática de lista de compras a partir dos itens "acabando").
- Agente de IA interno (chat, web + mobile) com escopo geral no sistema, incluindo leitura de nota fiscal para alimentar compras de estoque automaticamente (ver seção 4.5) — fase futura, fora do MVP.

---

## 8. Próximos Passos

1. Revisar este documento e ajustar o que for necessário.
2. Desenhar o schema técnico completo do banco de dados (tabelas, tipos de dados, relações, constraints).
3. Estruturar o projeto (backend Node.js + frontend React + PWA) e iniciar a construção do MVP do módulo financeiro.
