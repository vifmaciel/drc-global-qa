# Relatório de testes — API DRC Global v1 (Radar Pet) — Parte 3: Serviços, Nome e Bordas

**Data:** 29/12/2026
**Testador:** Vinícius Fernandes Maciel (QA Júnior)
**Ambiente:** `https://drcglobal.com.br/api/v1` — empresa de teste "Radar Pet" (tenant `radar-pet`), chave de integração de teste (válida até 05/01/2027)
**Ferramenta:** Newman / Postman CLI (execução em terminal e geração do relatório)
**Coleção:** `DRC Global — API v1 (Radar Pet) — Parte 3 — Serviços, Nome e Bordas` (29 requisições)

## Resumo

| | Requisições | Asserções | Passaram | Falharam |
|---|---|---|---|---|
| Parte 3 | 29 | 60 | 54 | 6 |

**Resultado: 54 de 60 asserções passaram.** Nenhum defeito novo na API. Das 6 falhas, 4 são efeito em cascata de uma limitação dos dados de teste (a empresa de teste tem só 1 profissional) e 1 foi um erro no próprio teste (corrigido — ver abaixo). O cenário que realmente não pôde ser testado foi o conflito entre dois profissionais no mesmo horário, porque ele precisa de 2 profissionais cadastrados.

Tempo médio de resposta: ~73 ms (máx. 987 ms, na primeira requisição).

## O que foi confirmado como correto

**Agendamento com serviço (CT-API-22/23):** criar com `serviceId` aplica o preço e a duração do serviço — o agendamento criado com o serviço "Avaliação" ficou com preço R$ 120,00 (12000 cents) e 45 minutos (12:00–12:45). Cancelamento em seguida funcionou.

**Agendamento por nome (CT-API-24/25/26/27):** criar só com `clientName` (sem `clientId`) funciona (201) e o agendamento sai com um `clientId` válido; criar com `clientId` **e** `clientName` juntos também funciona. Ambos cancelados depois sem problema.

**Bordas de valores (CT-API-32 a CT-API-40):** `durationMin` 5 (mínimo) e 600 (máximo) aceitos; `notes` com exatamente 1000 caracteres aceito; cliente com nome de 2 caracteres e de 120 caracteres aceitos; nome com 121 caracteres rejeitado com 400. Todos os limites se comportam como documentado.

**Consultas (CT-API-41 a CT-API-47):** availability com `professionalId` → 200; availability com `from` igual a `to` → 200 (sem 500); availability com período no passado → 200 (sem 500); agendamentos filtrados por status CANCELED e por `professionalId` → 200; logs com `limit=1` → 200 com no máximo 1 item; agendamentos com `limit=0` → 200 (sem 500).

## Falhas — análise uma a uma

### 1. A empresa de teste tem só 1 profissional (CT-API-00, preparação)

- **Esperado:** ao menos 2 profissionais (o site da barbearia mostra Lucas e Rafael)
- **Obtido:** só 1 profissional cadastrado na empresa "Radar Pet": Vinícius Fernandes (criado na configuração da empresa de teste)
- **Natureza:** não é defeito da API — é dado de teste. Os profissionais Lucas e Rafael pertencem à empresa de demonstração da barbearia, não à empresa "Radar Pet"
- **Impacto:** bloqueia o cenário de conflito entre dois profissionais (abaixo)

### 2. Conflito entre dois profissionais — NÃO PÔDE SER TESTADO (CT-API-29 e CT-API-31, 4 falhas em cascata)

- **Cenário:** criar o mesmo horário (07/01 10:00) com um segundo profissional → esperado 201 (sem conflito, porque o profissional é outro)
- **Obtido:** `409 Conflict` ("Este horário já está ocupado nesta empresa.") — porque não existe segundo profissional: o campo foi vazio, a API tratou como "sem profissional" e o conflito se aplicou (o que está correto — a Parte 2 já provou que o conflito vale mesmo sem profissional)
- **Em cascata:** o cancelamento do passo 29 (CT-API-31) falhou com 400 porque o agendamento nunca foi criado (id vazio) — validação correta, não é defeito
- **Para testar de verdade:** cadastrar um segundo profissional na empresa "Radar Pet" (por exemplo, Lucas ou Rafael) e rodar a Parte 3 de novo

### 3. Erro no teste, não na API (CT-API-22, duração)

- **O que aconteceu:** o teste comparava um campo `durationMin` na resposta do agendamento, mas a API não devolve esse campo — a duração só aparece como `startsAt`/`endsAt` (12:00–12:45 = 45 min, que é a duração do serviço)
- **Correção aplicada na coleção:** o teste agora calcula a duração como `endsAt - startsAt` e compara com a duração do serviço
- **O preço estava certo:** o `priceCents` do agendamento (12000) é igual ao preço do serviço — esse teste passou

## Acumulado da API (3 suítes)

| Suíte | Asserções | Passaram | Falharam |
|---|---|---|---|
| Smoke (caminho feliz) | 18 | 18 | 0 |
| Negativos e Bordas (Parte 2) | 35 | 33 | 2 (defeitos reais) |
| Parte 3 — Serviços, Nome e Bordas | 60 | 54 | 6 (4 em cascata + 1 dado de teste + 1 erro de teste) |
| **Total** | **113** | **105** | **8** |

**Defeitos reais confirmados até agora (2):** CT-API-06 (a API aceita agendamento no passado) e CT-API-18 (availability com período invertido devolve 500 em vez de 400). Ambos já enviados ao Denis no relatório da Parte 2.

## Próximos passos

1. Denis: cadastrar um segundo profissional na empresa "Radar Pet" para destravar o cenário de conflito entre profissionais, e corrigir os 2 defeitos (CT-API-06 e CT-API-18)
2. Retestar: rodar as 3 coleções de novo após as correções (regressão completa: 113 asserções)
3. Próxima frente: mapear e testar o painel da empresa (main panel) e o Painel Mecânicos, conforme a escolha de uma superfície para focar
