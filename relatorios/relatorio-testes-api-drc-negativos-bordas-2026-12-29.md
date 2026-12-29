# Relatório de testes — API DRC Global v1 (Radar Pet) — Negativos e Bordas

**Data:** 29/12/2026
**Testador:** Vinícius Fernandes Maciel (QA Júnior)
**Ambiente:** `https://drcglobal.com.br/api/v1` — empresa de teste "Radar Pet" (tenant `radar-pet`), chave de integração de teste (válida até 05/01/2027)
**Ferramenta:** Postman (execução) + Newman / Postman CLI (execução em terminal e geração do relatório) — sem custo
**Coleções:** `DRC Global — API v1 (Radar Pet)` (smoke) e `DRC Global — API v1 (Radar Pet) — Negativos e Bordas` (este relatório)

## Resumo

| Suíte | Requisições | Asserções | Passaram | Falharam |
|---|---|---|---|---|
| Smoke (caminho feliz, todos os endpoints) | 10 | 18 | 18 | 0 |
| Negativos e Bordas | 23 | 35 | 33 | 2 |
| **Total** | **33** | **53** | **51** | **2** |

**Resultado: 51 de 53 asserções passaram.** Os 2 únicos problemas são 2 defeitos reais, descritos abaixo. O restante — validação de entrada, conflito de horário, cancelamento, cadastro de clientes e limites de consulta — se comportou como esperado.

Tempo médio de resposta: ~73 ms (máx. 259 ms, na primeira requisição).

## Defeito 1 — A API aceita agendamento no passado

- **Cenário:** CT-API-06 — Criar agendamento no passado → esperado 400
- **Requisição:** `POST /appointments` com `startsAt` em 01/12/2026 09:00 (data passada) e cliente TESTE válido
- **Esperado:** `400 Bad Request` (data no passado deve ser rejeitada)
- **Obtido (primeira execução, Postman, 29/12 ~10:33):** `200 OK` — o agendamento foi criado no passado
- **Obtido (re-execução, Newman, 29/12 ~10:48):** `409 Conflict` com o corpo `{"ok":false,"error":"Este horário já está ocupado nesta empresa. Escolha outro horário."}` — o 409 acontece porque o agendamento do passado criado na primeira execução ainda existe; ele só confirma que a criação original passou
- **Severidade:** alta — um cliente pode agendar (e o sistema aceita) um horário que já passou; esse agendamento fica na agenda como pendente
- **Evidência extra:** o agendamento de teste do passado (01/12/2026 09:00, cliente TESTE API) ficou com status SCHEDULED no sistema e precisa ser cancelado (ver "Dados de teste" abaixo)

## Defeito 2 — Availability com período invertido devolve 500

- **Cenário:** CT-API-18 — Availability com `from` maior que `to` → esperado 400
- **Requisição:** `GET /availability?from=2027-01-10&to=2027-01-05` (início depois do fim)
- **Esperado:** `400 Bad Request`
- **Obtido:** `500 Internal Server Error` com o corpo `{"ok":false,"error":"Intervalo inválido."}`
- **Severidade:** média — a validação existe (a mensagem "Intervalo inválido." está correta), mas o código de status está errado: um erro de entrada do usuário deve ser 400, não 500. Um 500 sugere falha do servidor e pode disparar alertas de monitoramento à toa
- **Contraste:** o caso parecido (período maior que 31 dias, CT-API-19) devolve `400` corretamente — então só o período invertido está com o status errado

## O que foi confirmado como correto

**Validação de entrada (6/6):** criar sem `startsAt`, sem cliente, com `clientId` inexistente (404), com `durationMin` 601 (acima do máximo 600), com `notes` acima de 1000 caracteres — todos rejeitados com 400/404 e mensagem clara.

**Conflito de horário (5/5):** criar no mesmo horário com o mesmo profissional → 409; criar no mesmo horário **sem** profissional → 409 também. Ou seja, a API verifica conflito mesmo sem profissional informado (o comportamento é mais rigoroso do que a hipótese inicial, que previa que sem profissional não haveria verificação). Cancelar o agendamento criado libera o horário.

**Cancelamento (4/4):** cancelar agendamento existente → 200; cancelar um já cancelado → 200 (idempotente, não dá erro); cancelar com id inexistente → 404.

**Clientes (4/4):** criar sem nome → 400; nome de 1 caractere → 400; criar com telefone novo → 201; criar de novo com o **mesmo** telefone → reutiliza o mesmo cliente (mesmo id), não duplica.

**Consultas e limites (3/3):** período maior que 31 dias → 400; `limit=501` em agendamentos → 200 com no máximo 500 itens; `limit=201` em logs → 200 com no máximo 200 itens.

**Criação sem serviço:** um agendamento criado sem serviço entra como "Atendimento" com preço 0 — comportamento confirmado na API e é a origem do preço R$ 1,00 visto no site (o site soma R$ 1,00 a um preço 0; o ponto de R$ 1,00 já está no relatório dos 14 pontos do site).

## Dados de teste criados (limpeza)

Tudo com nomes "TESTE", para não misturar com dados reais:

- Cliente "TESTE API" (criado pelo Denis) — usado em todos os cenários
- Cliente "TESTE REUSO" (telefone 11999999999) — criado e reutilizado nos cenários de cliente
- Agendamento 05/01/2027 09:00–09:30 — criado e cancelado (não ocupa a agenda)
- Agendamento 06/01/2027 10:00 — criado e cancelado (não ocupa a agenda)
- **Pendente: agendamento 01/12/2026 09:00 (cliente TESTE API), status SCHEDULED** — criado pela primeira execução do CT-API-06, antes de o defeito ser conhecido. Precisa ser cancelado (via `POST /appointments/cancel` com o id dele, listado em `GET /appointments`).

## Como reproduzir

Com a coleção exportada e a chave de teste:

```
npx -y newman run "postman-drc-api-v1-negativos-bordas.json" --env-var "apiKey=<chave de teste>" --reporters cli,json --reporter-json-export resultado.json
```

O run leva ~3 segundos e gera `resultado.json` com todos os resultados. A coleção está versionada junto com este relatório.

## Regressão

As duas coleções juntas (smoke + negativos e bordas) são a suíte de regressão da API: 33 requisições, 53 asserções. Depois de cada correção do Denis, basta rodar as duas de novo e conferir se continua 53/53 — qualquer desvio é um defeito novo ou uma regressão.

## Próximos passos

1. Corrigir os 2 defeitos (CT-API-06 e CT-API-18) e avisar para retestar
2. Cancelar o agendamento de teste do passado (01/12/2026 09:00)
3. Re-rodar as duas coleções após a correção (regressão completa)
4. Próxima frente: mapear e testar o painel da empresa (main panel) e o Painel Mecânicos, conforme a escolha de uma superfície para focar
