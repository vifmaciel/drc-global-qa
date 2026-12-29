# DRC Global — QA (Testes de API e Site)

Testes de qualidade do sistema DRC Global (agendamento para comércios), feitos de forma independente por mim, Vinícius Fernandes Maciel, como **QA Tester** — com autorização do desenvolvedor do sistema (Denis Cardoso) para testar e publicar este trabalho como portfólio.

**Eu não sou o dono nem o desenvolvedor do DRC Global.** Meu papel aqui é testar, encontrar falhas e documentar. O sistema em si é do Denis; este repositório é o meu trabalho de testes sobre ele.

## O que tem aqui

- **`postman/`** — 5 coleções Postman/Newman da API v1 (empresa de teste "Radar Pet"):
  - Smoke (saúde, agenda, clientes, catálogo, logs)
  - Negativos e Bordas (validações, conflitos, limites)
  - Parte 3 — Serviços, nome e bordas (inclui o teste de conflito entre 2 profissionais)
  - Parte 4 — Mecânicos (ordens de serviço)
  - Parte 5 — Integração e bordas finais
- **`playwright/`** — teste automatizado do site da barbearia (reserva até a confirmação, com ritmo humano).
- **`relatorios/`** — relatórios dos testes: 14 pontos do site, API por parte e regressão completa.
- **`esqueleto-proximo-escopo-painel-e-site-drc.md`** — esqueleto dos testes manuais dos painéis e do site (objetivo, pré-condições e critério de aceite por cenário).
- **`rodar-regressao-drc.bat`** — roda as 5 coleções em sequência no Windows e gera os arquivos de resultado.
- **`portfolio-drc-qa-case-study.md`** — o case completo do trabalho.

## Resultado da regressão (29/12/2026)

**211 de 216 asserções passando.**

| Coleção | Resultado |
|---|---|
| Smoke | 19/19 |
| Negativos e Bordas | 35/35 |
| Parte 3 | 55/60 |
| Parte 4 — Mecânicos | 50/50 |
| Parte 5 | 52/52 |

As 5 correções do desenvolvedor foram confirmadas (disponibilidade após agendar, passado → 400, lista por cliente, busca por telefone, período invertido → 400). Falhas restantes: o conflito de agendamento é verificado por empresa, não por profissional (dois profissionais não conseguem atender no mesmo horário), e o agendamento com `serviceId` não traz `durationMin` na resposta. Detalhes em `relatorios/relatorio-regressao-api-drc-2026-12-29.md`.

## Como rodar

Pré-requisitos: Node.js + Newman (`npm i -g newman`). Para o teste Playwright: `npm i -D @playwright/test` e `npx playwright install chromium`.

```bash
# 1. Coloque a sua chave de teste (nunca commite a chave real)
# 2. Rode as coleções (exemplo — Smoke):
npx newman run postman/postman-drc-api-v1.json \
  --env-var "apiKey=SUA_CHAVE_DE_TESTE_AQUI" \
  --env-var "clientId=ID_DO_CLIENTE_TESTE" \
  --reporters cli,json --reporter-json-export resultado-smoke.json
```

No Windows, edite `rodar-regressao-drc.bat` com a sua chave e dê dois cliques — ele roda as 5 coleções e gera os 5 arquivos `resultado-*.json`.

**A chave de teste é temporária e pessoal: chega por e-mail, expira, e nunca deve ser commitada neste repositório.**

## Regras deste trabalho

- Só dados de teste (tudo marcado TESTE). Nada de dado real.
- Escopo antes de executar: cada teste tem objetivo, pré-condições e critério de aceite definidos antes de rodar.
- Relatório de cada rodada vai para `relatorios/`.
