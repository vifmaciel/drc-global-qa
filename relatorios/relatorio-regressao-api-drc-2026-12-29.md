# Relatório de Regressão — API DRC Global (Radar Pet)

**Data:** 29/12/2026
**Contexto:** reteste das 5 correções publicadas pelo Denis + regressão completa das 5 coleções, rodadas via Newman (terminal), com a mesma chave de teste.

## Resultado geral

| Coleção | Asserções | Passaram | Falharam |
|---|---|---|---|
| Smoke | 19 | 19 | 0 |
| Negativos e Bordas (v2) | 35 | 35 | 0 |
| Parte 3 — Serviços, Nome e Bordas | 60 | 55 | 5 |
| Parte 4 — Mecânicos | 50 | 50 | 0 |
| Parte 5 — Integração e Bordas Finais | 52 | 52 | 0 |
| **Total** | **216** | **211** | **5** |

> Atualização: a Parte 3 foi rodada de novo depois de criar o 2º profissional (Alex teste) no painel — subiu de 54 para 55 e revelou o defeito novo abaixo.

## As 5 correções — todas confirmadas

1. **Disponibilidade após agendar (CT-API-48):** o slot das 10:00 aparece `free: false` depois do agendamento e volta a `free: true` depois do cancelamento. **Confirmado.**
2. **Agendamento no passado (CT-API-06 e CT-API-54a):** criar no passado e hoje em horário passado retornam **400**. **Confirmado.**
3. **Lista por cliente/profissional (CT-API-53b):** a listagem agora traz o agendamento criado minutos antes (janela ampla). **Confirmado.**
4. **Busca de cliente por telefone (CT-API-57):** buscar `11988887777` encontra o cliente TESTE REUSO. **Confirmado.**
5. **Período invertido na disponibilidade (CT-API-18):** `from` maior que `to` retorna **400** (antes era 500). **Confirmado.**

## Correção de um item do relatório anterior (honestidade)

O **CT-API-48** foi reportado antes como defeito da API ("a disponibilidade não atualiza depois de agendar"). **Estava errado: o defeito era do meu teste, não da API.** O teste procurava o horário pelo código de tempo errado (09:00 em vez de 10:00). Conferindo a resposta do teste original, o slot das 10:00 já aparecia ocupado — a API sempre esteve certa. O teste foi corrigido e o item sai da lista de defeitos. Peço desculpas pelo ruído.

## As 5 falhas restantes (Parte 3)

**Defeito novo e real — conflito verificado por empresa, não por profissional (CT-API-29):**
- Com 2 profissionais cadastrados (Alex teste e Vinícius Fernandes), criar um agendamento às 10:00 com o profissional 2, no mesmo horário em que o profissional 1 já tem agendamento, retorna **409** com a mensagem *"Este horário já está ocupado nesta empresa. Escolha outro horário."*
- O teste enviou o `professionalId` correto do profissional 2 — o bloqueio é da API, não do teste. A verificação de conflito é por empresa inteira, não por profissional, o que impede dois profissionais de atenderem em paralelo no mesmo horário.
- CT-API-31 (2x) é só a cascata: como o agendamento do passo 29 não foi criado, não há nada para cancelar.
- Esse era o teste que estava bloqueado antes (faltava o 2º profissional). Agora que o profissional existe, o teste roda — e mostra o defeito.
- Observação: o 2º profissional ("Alex teste") foi criado só com o nome — sem especialidade, telefone, e-mail ou horários de trabalho. Isso não explica o 409: o agendamento com esse profissional foi criado normalmente (CT-API-28 passou), então ele está apto a receber agendamentos. O bloqueio é a regra de conflito da API.

**1 achado pré-existente (não mudou):**
- CT-API-22 — agendamento criado com `serviceId` traz o `priceCents` do serviço, mas a resposta **não inclui `durationMin`** (o serviço tem 45 min). O agendamento tem `startsAt`/`endsAt`, então a duração dá para calcular, mas o campo não vem na resposta.

## Confirmações pedidas pelo Denis

- **Agendamento TESTE de 01/12/2026 09:00:** já estava **cancelado** (confirmado no painel em 29/12), por isso não houve cancelamento via API no reteste — não havia nada a cancelar.
- **Limpeza:** os testes criam e cancelam os próprios agendamentos. Na Parte 4, as ordens de teste foram canceladas, exceto uma que ficou ENTREGUE (permanece no histórico, não pode ser cancelada — comportamento esperado).

## Conclusão

Nenhuma regressão encontrada. As 5 correções estão funcionando e as coleções Smoke, Negativos, Mecânicos e Parte 5 estão 100% verdes. A Parte 3 subiu de 54 para 55 com o 2º profissional criado — e revelou 1 defeito real novo (conflito por empresa em vez de por profissional). Resta acompanhar esse defeito e o achado do `durationMin`.
