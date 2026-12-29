# Regressão da API DRC Global — pós-correção do CT-API-29

**Data:** 29/12/2026 (tarde) · **Execução:** suíte única (`.bat`) — reteste CT-29 + 5 coleções, uma só execução · **Resultado: 245/248 (3 falhas)**

| Coleção | Resultado |
|---|---|
| Reteste CT-29 (bloqueio por profissional) | 32/32 |
| Smoke | 19/19 |
| Negativos e Bordas | 35/35 |
| Parte 3 — Serviços, Nome e Bordas | 59/60 |
| Parte 4 — Mecânicos | 50/50 |
| Parte 5 — Integração e Bordas Finais | 50/52 |

## Reteste CT-API-29 — CORRIGIDO E CONFIRMADO (32/32)

O bloqueio por horário agora é por profissional, como combinado. Validado:

1. Mesmo profissional, mesmo horário: continua 409.
2. Profissional diferente, mesmo horário: permitido (201) — era o defeito.
3. Availability sem filtro: `free: true` enquanto houver um profissional livre; `professionalIds` lista só quem está livre.
4. Availability com filtro de cada profissional reflete só aquele profissional.
5. Com os dois ocupados: `free: false`, lista vazia.
6. Cancelado não bloqueia; começar no fim de outro continua permitido.

## As 3 falhas — classificação

### 1. CT-API-22 (Parte 3) — defeito real, pré-existente, ainda aberto
Criar agendamento com `serviceId` retorna `priceCents` mas NÃO retorna `durationMin` na resposta (esperado 45, veio `undefined`). Já era conhecido antes desta regressão; não foi corrigido nesta publicação.

### 2. CT-API-48c (Parte 5) — NÃO é defeito: expectativa do teste desatualizada
Após reservar UM profissional, o slot sem filtro continua livre (o outro profissional está livre). É a correção do CT-API-29 funcionando. O teste esperava o comportamento antigo (bloqueio por empresa inteira). O teste precisa ser atualizado, não a API.

### 3. CT-API-53b (Parte 5) — NÃO é defeito: artefato do teste (paginação)
O teste busca o agendamento criado na execução (`apptY`, 08/01) numa lista por cliente com `limit=50`. A lista voltou exatamente 50 registros, ordenada por data (mais antiga primeiro), e o cliente já tem mais de 50 agendamentos — o `apptY` ficou fora da primeira página. A API respeitou o limite pedido. O teste precisa de `limit` maior ou filtro por data.

## Nota honesta sobre as execuções anteriores (20/32)

As 4 primeiras execuções do reteste falharam com 400 `startsAt: Invalid input` / `body: JSON inválido` — e a causa era NOSSA, não da API: a coleção de reteste tinha os corpos com aspas duplamente escapadas (JSON inválido de verdade). A mensagem de erro detalhada que o Denis publicou foi o que permitiu identificar isso. Corrigimos a coleção e o reteste passou 32/32. O deploy dele estava certo o tempo todo.

## Painel (PA-01, manual)
Agendamento criado no painel (TESTE API, Avaliação, 05/01/2027 10:00, Alex teste) aparece na API com os mesmos dados (`apt_my8zdkkn8517319fd894`, `source: ADMIN`). Painel e API concordam.
