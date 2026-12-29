# Relatório de testes — API DRC Global v1 (Radar Pet) — Parte 5: Integração e Bordas Finais

**Data:** 29/12/2026
**Testador:** Vinícius Fernandes Maciel (QA Júnior)
**Ambiente:** `https://drcglobal.com.br/api/v1` — empresa de teste "Radar Pet" (tenant `radar-pet`), mesma chave de integração de teste (válida até 05/01/2027)
**Ferramenta:** Newman / Postman CLI (execução em terminal e geração do relatório)
**Coleção:** `DRC Global — API v1 (Radar Pet) — Parte 5 — Integração e Bordas Finais` (24 requisições)

## Resumo

| | Requisições | Asserções | Passaram | Falharam |
|---|---|---|---|---|
| Parte 5 — Integração e Bordas Finais | 24 | 52 | 48 | 4 |

**Resultado: 48 de 52 asserções passaram. 4 falhas de asserção. Nenhum erro de script de teste.**

**Nota:** a primeira execução (46/49) teve 3 erros de script meus (`startsAt` tratado como texto — na resposta ele é um número). A coleção foi corrigida e rodada de novo: agora são 52 asserções, sem erro de script, e o CT-API-48c falha como defeito real (confirmado pelo próprio teste).

## Novos achados

### Defeito novo — CT-API-48: a disponibilidade não atualiza depois de agendar

O slot das 10:00 de 08/01/2027 estava livre antes do agendamento (`free: true`). Depois de criar o agendamento para esse horário, a disponibilidade **continuou mostrando o slot como livre** (`free: true`). Depois de cancelar, continuou livre (correto).

Ou seja: a API de disponibilidade não reflete os agendamentos criados. Quem consulta a disponibilidade para escolher um horário vê um horário ocupado como livre — e só descobre o conflito na hora de confirmar (409). O bloqueio de conflito na criação funciona; o problema é só a leitura da disponibilidade.

### Defeito — CT-API-54a: agendamento de hoje em horário passado é aceito (extensão do CT-API-06)

Criar um agendamento para hoje (29/12/2026) às 10:08 — uma hora no passado no momento do teste (~11:08) — retornou 200 e o agendamento foi criado com status SCHEDULED. Esperado: 400.

Isso confirma que a validação de data passada não existe: nem para datas passadas (CT-API-06), nem para hoje em horário passado. O agendamento de teste foi cancelado em seguida (limpeza).

### Achado — CT-API-53b: a lista por cliente não devolve todos os agendamentos

`GET /appointments?clientId=...&limit=50` devolveu só **1 agendamento** (um antigo, CANCELED, de 04/01) e **não devolveu** o agendamento SCHEDULED criado minutos antes (08/01 17:00, com notes "TESTE notes"). O agendamento existia — foi cancelado logo depois, com 200.

Causa ainda não identificada: pode ser janela de datas padrão, paginação ou defeito na lista. Precisa de investigação do desenvolvedor — a lista é o que alimenta o histórico do cliente no painel.

### Achado — CT-API-57: a busca de clientes não encontra por telefone

`GET /clients?search=11999999999` devolveu lista vazia. A busca por nome funciona ("TESTE", "TESTE EMAIL" encontram os clientes). Ou seja: a busca cobre o nome, mas não o telefone — mesmo o telefone estando salvo (5511999999999, do qual "11999999999" é parte).

## O que foi confirmado como correto

- **Logs (CT-API-50):** `GET /logs` devolve 200 e lista não vazia — as ações são registradas.
- **Cliente com e-mail (CT-API-51):** criar cliente com e-mail funciona e o e-mail fica salvo (confirmado pela busca por nome).
- **Reuso por telefone (CT-API-52):** mesmo nome com telefone diferente cria um cliente novo, com id diferente — o reuso é por telefone, não por nome.
- **Vínculo ordem–agendamento (CT-API-55):** criar uma ordem de serviço com `appointmentId` funciona e a consulta devolve o `appointmentId` vinculado.
- **Filtros combinados (CT-API-56):** `status + professionalId` devolve 200.
- **Availability com durationMin (CT-API-49):** `durationMin=60` devolve 200.
- **Cancelamento (CT-API-48d, 53c, 54b, 55d, 55e):** todos os agendamentos e a ordem de teste foram cancelados (limpeza feita).

## Erros de teste (meus — corrigidos e confirmados)

Os 3 testes de disponibilidade (CT-API-48a, 48c, 48e) quebraram na primeira execução com `TypeError` porque eu tratei `startsAt` como texto — na resposta ele é um número (epoch em milissegundos, ex.: 1799409600000). A coleção foi corrigida (comparação numérica) e rodada de novo: 0 erros de script, e o CT-API-48c agora falha como defeito real, provado pelo teste.

## Acumulado da API (5 suítes)

| Suíte | Asserções | Passaram | Falharam |
|---|---|---|---|
| Smoke (caminho feliz) | 18 | 18 | 0 |
| Negativos e Bordas (Parte 2) | 35 | 33 | 2 (defeitos) |
| Parte 3 — Serviços, Nome e Bordas | 60 | 54 | 6 (sem defeito novo) |
| Parte 4 — Mecânicos | 50 | 50 | 0 |
| Parte 5 — Integração e Bordas Finais | 52 | 48 | 4 (2 defeitos + 2 achados) |
| **Total** | **215** | **203** | **12** |

**Defeitos reais confirmados até agora (4):** CT-API-06 (agendamento no passado), CT-API-54a (hoje em horário passado — mesma raiz do 06), CT-API-18 (availability com período invertido devolve 500 em vez de 400), CT-API-48 (disponibilidade não atualiza depois de agendar). **Achados a investigar (2):** CT-API-53b (lista por cliente incompleta), CT-API-57 (busca de clientes não encontra por telefone).

## Próximos passos

1. Denis: corrigir os defeitos (CT-API-06/54a, CT-API-18, CT-API-48) e investigar os achados (CT-API-53b, CT-API-57); cancelar o agendamento de teste do passado (01/12/2026 09:00).
2. Vinícius: rodar a Parte 5 corrigida de novo (confirma o CT-API-48); criar o 2º profissional no painel da Radar Pet e rodar a Parte 3 de novo (destrava o teste de conflito).
3. Retestar: rodar as 5 coleções de novo após as correções (regressão completa: 215 asserções).
4. Próxima frente: automatizar o agendamento no site da barbearia com Playwright (SB-01) e executar o roteiro manual dos painéis.
