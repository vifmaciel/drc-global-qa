# Relatório de testes — API DRC Global v1 (Radar Pet) — Parte 4: Mecânicos (Ordens de Serviço)

**Data:** 29/12/2026
**Testador:** Vinícius Fernandes Maciel (QA Júnior)
**Ambiente:** `https://drcglobal.com.br/api/v1` — empresa de teste "Radar Pet" (tenant `radar-pet`), mesma chave de integração de teste (válida até 05/01/2027)
**Ferramenta:** Newman / Postman CLI (execução em terminal e geração do relatório)
**Coleção:** `DRC Global — API v1 (Radar Pet) — Parte 4 — Mecânicos (Ordens de Serviço)` (26 requisições)

## Resumo

| | Requisições | Asserções | Passaram | Falharam |
|---|---|---|---|---|
| Parte 4 — Mecânicos | 26 | 50 | 50 | 0 |

**Resultado: 50 de 50 asserções passaram. Nenhum defeito encontrado nos endpoints de ordens de serviço.**

Tempo médio de resposta: ~107 ms (máx. 253 ms, na primeira requisição).

## O que foi confirmado como correto

**Criar e consultar (CT-MEC-01/02):** criar ordem com o exemplo da documentação funciona (200) e a consulta pelo id devolve a mesma ordem, com todos os campos (cliente, telefone, veículo, ano, placa, sintoma).

**Mensagens (CT-MEC-03):** adicionar mensagem à ordem funciona (200).

**Atualização (CT-MEC-04):** PATCH do sintoma funciona e o campo volta atualizado na resposta.

**Fluxo de status (CT-MEC-05 a CT-MEC-08):** a ordem passou por todos os status em sequência — aprovada → em_execucao → pronta → entregue — cada um confirmado na resposta.

**Cancelar entregue é bloqueado (CT-MEC-09):** cancelar uma ordem já entregue devolve `409 Conflict`, como documentado.

**Validação (CT-MEC-10 a CT-MEC-16):** criar sem `clientName` → 400; sem `vehicle` → 400; com status inválido → 400; consultar/atualizar ordem inexistente → 404; mensagem sem `text` → 400; mensagem em ordem inexistente → 404.

**Consultas (CT-MEC-17 a CT-MEC-20):** filtro por status → 200; busca por `TESTE` → 200; `limit=1` → 200 com no máximo 1 item; `limit=301` → 200 com no máximo 300 itens (o servidor limita em vez de dar erro).

**Cancelar (CT-MEC-21 a CT-MEC-23):** cancelar ordem aberta → 200; cancelar uma ordem já cancelada → 200 (idempotente, não dá erro).

**Total calculado pelo servidor (CT-MEC-24/25):** criar ordem com peças R$ 150,00 (15000 cents) + mão de obra R$ 80,00 (8000 cents) e sem `totalCents` — o servidor calculou o total sozinho: R$ 230,00 (23000 cents).

## Dados de teste criados (limpeza)

Tudo com nomes "TESTE":

- Ordem 1 (`wo_my8ryq4rb8894bd522ae`, cliente TESTE API, veículo TESTE Modelo, placa TST0A00) — status **entregue**. Não pode ser cancelada (o cancelamento de entregue é bloqueado com 409) — fica no histórico como entregue.
- Ordem 2 (`wo_my8rysxp13610c3c58c0`, cliente TESTE API 2) — status **cancelada**.
- Ordem 3 (`wo_my8rytao5709c6ba14e6`, cliente TESTE API 3) — status **cancelada**.

## Acumulado da API (4 suítes)

| Suíte | Asserções | Passaram | Falharam |
|---|---|---|---|
| Smoke (caminho feliz) | 18 | 18 | 0 |
| Negativos e Bordas (Parte 2) | 35 | 33 | 2 (defeitos reais) |
| Parte 3 — Serviços, Nome e Bordas | 60 | 54 | 6 (4 em cascata + 1 dado de teste + 1 erro de teste) |
| Parte 4 — Mecânicos | 50 | 50 | 0 |
| **Total** | **163** | **155** | **8** |

**Defeitos reais confirmados até agora (2, ambos na API de agendamentos):** CT-API-06 (a API aceita agendamento no passado) e CT-API-18 (availability com período invertido devolve 500 em vez de 400). Ambos já enviados ao Denis.

## Próximos passos

1. Denis: corrigir os 2 defeitos (CT-API-06 e CT-API-18) e cancelar o agendamento de teste do passado (01/12/2026 09:00).
2. Vinícius: criar o 2º profissional no painel da Radar Pet e rodar a Parte 3 de novo (destrava o teste de conflito entre profissionais).
3. Retestar: rodar as 4 coleções de novo após as correções (regressão completa: 163 asserções).
4. Próxima frente: testar o painel da Radar Pet por dentro (Agenda, Serviços, Comandas, Caixa, Estoque) e o painel dos Mecânicos pelo formulário.
