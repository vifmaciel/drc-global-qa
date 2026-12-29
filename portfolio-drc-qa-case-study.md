# DRC Global — Testes de QA (Portfólio)

**Papel:** Tester / QA — o sistema é do desenvolvedor Denis Cardoso. Testei com a autorização dele, com acesso de teste (28/12/2026 a 05/01/2027), usando dados de teste (nomes "TESTE"). Não sou o desenvolvedor nem o dono do sistema.

**Período:** 28/12/2026 – em andamento (acesso de teste até 05/01/2027)

## Resumo

Testes exploratórios e de API no DRC Global, um sistema de gestão para empresas de agendamento (clínicas, estúdios, barbearias, oficinas). O trabalho cobre o site público de uma empresa, a API de agendamentos e ordens de serviço, e o painel da empresa — com escopo definido antes de testar, evidências registradas e regressão automatizada.

**Números até agora:** 14 pontos no site + 203 de 215 asserções na API (5 suítes) + 4 defeitos reais encontrados e reportados ao desenvolvedor.

## Escopo

O sistema tem 3 empresas (tenants) isoladas. Cada uma foi testada no que lhe cabia:

| Empresa | O que é | O que foi testado |
|---|---|---|
| **Cardoso (barbearia)** | Empresa de demonstração do desenvolvedor | Site público (agendamento, loja, preços, textos) — 14 pontos |
| **Radar Pet** | Empresa de teste criada para mim | API de agendamentos (3 suítes) + painel do dono (em andamento) |
| **Mecânicos** | Empresa de um mecânico que o desenvolvedor prospecta | API de ordens de serviço (1 suíte, 50/50) |

## Método

1. **Escopo antes de testar.** Cada frente ganhou cenários positivos, negativos e de borda antes da execução — nada de "sair clicando". O escopo da API está em `escopo-testes-drc-dois-perfis.md`.
2. **API com Postman + Newman.** As coleções rodam no Postman e no terminal (Newman), que gera o relatório com os resultados — sem custo. As 4 coleções juntas são a suíte de regressão: roda tudo de novo depois de cada correção e qualquer desvio é um defeito novo.
3. **Evidência, não opinião.** Cada defeito tem o que foi enviado, o que voltou (status + corpo da resposta) e o passo a passo para reproduzir.
4. **Dados de teste isolados.** Tudo com nomes "TESTE", na empresa de teste. Nada de dado real tocado, nada apagado (a API não apaga — o que é cancelado fica no histórico como cancelado).

## Resultados

| Frente | Requisições / casos | Passaram | Falharam |
|---|---|---|---|
| Site da barbearia (exploratório) | 14 pontos | — | 14 pontos a corrigir |
| API — Smoke (caminho feliz) | 10 req. / 18 asserções | 18 | 0 |
| API — Negativos e Bordas | 23 req. / 35 asserções | 33 | 2 (defeitos) |
| API — Parte 3 (serviço, nome, bordas) | 29 req. / 60 asserções | 54 | 6 (sem defeito novo) |
| API — Parte 4 (Mecânicos) | 26 req. / 50 asserções | 50 | 0 |
| API — Parte 5 (Integração e Bordas) | 24 req. / 52 asserções | 48 | 4 (2 defeitos + 2 achados) |
| **Total API** | **112 req. / 215 asserções** | **203** | **12** |

## Defeitos encontrados (reportados ao desenvolvedor)

1. **A API aceita agendamento no passado.** Criar um agendamento em 01/12/2026 retornou 200 e o agendamento foi criado. Esperado: 400. O agendamento de teste ficou SCHEDULED e foi pedido o cancelamento.
2. **Availability com período invertido devolve 500.** `GET /availability?from=2027-01-10&to=2027-01-05` retornou 500 com o corpo `{"ok":false,"error":"Intervalo inválido."}`. A validação existe (a mensagem está certa), só o status está errado — devia ser 400.
3. **A disponibilidade não atualiza depois de agendar — CORRIGIDO 29/12: era um erro do MEU teste, não da API.** O teste procurava o slot pelo epoch 1799409600000, que é 09:00 e não 10:00 (o certo é 1799413200000). A resposta original já mostrava o slot das 10:00 com `free: false` depois do agendamento — a API sempre esteve certa. O teste foi corrigido e o item sai da lista de defeitos.
4. **Hoje em horário passado também é aceito.** Agendamento para hoje às 10:08 (teste rodado ~11:08) foi criado com 200 — mesma raiz do defeito 1.

## Comportamentos confirmados (o que funciona)

- **Validação de entrada:** campos obrigatórios, limites (durationMin 5–600, notes até 1000 caracteres, nome 2–120 caracteres) e ids inexistentes — todos rejeitados com 400/404 e mensagem clara.
- **Conflito de horário:** vale com profissional e sem profissional (a API é mais rigorosa do que a hipótese inicial). Cancelar libera o horário.
- **Cancelamento idempotente:** cancelar algo já cancelado devolve 200, não erro.
- **Cliente reutilizado por telefone:** criar com o mesmo telefone reutiliza o mesmo cliente, não duplica.
- **Preço e duração do serviço:** agendamento com serviço herda o preço (R$ 120,00) e a duração (45 min) do serviço.
- **Ordens de serviço:** fluxo completo de status, cancelamento de entregue bloqueado (409), total calculado pelo servidor (peças + mão de obra).
- **Limites de consulta:** `limit` acima do máximo é limitado (500/300/200), não dá erro.
- **Agendamento no site de ponta a ponta (SB-01, Playwright, 29/12 — PASSOU):** o fluxo completo funciona (serviço → profissional → dia/horário → dados → "Horário marcado!") e o horário some da agenda depois de reservado — 14:00 sumiu após o primeiro agendamento e 15:00 sumiu após o segundo. Ou seja, o defeito CT-API-48 (a disponibilidade da API não atualiza) **não aparece no site**: a lista de horários do site filtra os ocupados corretamente. O teste roda em ritmo humano (pausa de 2s entre as ações) e com o navegador visível (`--headed`).

## Arquivos (evidências)

- `mapeamento-drc-cardoso-2026-12-28.md` — mapa do site da barbearia
- `relatorio-testes-drc-14-pontos-2026-12-29.md` — os 14 pontos do site
- `escopo-testes-drc-dois-perfis.md` — escopo de testes (perfis, API, regressão)
- `relatorio-testes-api-drc-negativos-bordas-2026-12-29.md` — API Partes 1 e 2
- `relatorio-testes-api-drc-parte-3-2026-12-29.md` — API Parte 3
- `relatorio-testes-api-drc-parte-4-mecanicos-2026-12-29.md` — API Parte 4 (Mecânicos)
- `relatorio-testes-api-drc-parte-5-2026-12-29.md` — API Parte 5 (Integração e Bordas)
- `postman-drc-api-v1-parte-5.json` — coleção Parte 5
- `drc-site-booking.spec.js` — teste Playwright do agendamento no site da barbearia (SB-01) — **PASSOU 29/12, 1 passed em 24.7s**
- `postman-drc-api-v1.json` — coleção Smoke
- `postman-drc-api-v1-negativos-bordas.json` — coleção Negativos e Bordas
- `postman-drc-api-v1-parte-3.json` — coleção Parte 3
- `postman-drc-api-v1-parte-4-mecanicos.json` — coleção Parte 4 (Mecânicos)
- `mapa-o-que-estamos-testando-drc.md` — mapa simples do que está sendo testado

## O que aprendi

- Testar um sistema pronto é diferente de testar o que se está programando: o escopo vem antes, e o teste prova a regra — o que desvia da regra é defeito.
- Uma hipótese refutada também é resultado: eu esperava que sem profissional não houvesse verificação de conflito — a API verifica mesmo assim. Testar é também descobrir que o sistema é melhor do que se imaginava.
- Nem toda falha é defeito do sistema: 4 das 6 falhas da Parte 3 eram falta de dado de teste (só 1 profissional cadastrado) e 1 era erro no meu próprio teste. Separar defeito real de problema de teste faz parte do trabalho.
- Relatório bom é o que o desenvolvedor consegue reproduzir: o que foi enviado, o que voltou, e o passo a passo — sem achismo.

## Em andamento

- Testar o painel da Radar Pet por dentro (Agenda, Serviços, Comandas, Caixa, Estoque).
- Criar o 2º profissional na Radar Pet e rodar a Parte 3 de novo (destrava o teste de conflito entre profissionais).
- Re-rodar as 4 coleções após as correções do desenvolvedor (regressão completa: 163 asserções).
- Testar o painel dos Mecânicos por dentro — o desenvolvedor orientou que não precisa (o cliente só usará os relatórios mensais), mas decidi testar mesmo assim: é portfólio, e testar não faz mal (dados de teste).
