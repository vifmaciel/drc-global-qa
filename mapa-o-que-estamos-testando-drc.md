# O que estamos testando — DRC (mapa simples)

Atualizado em 29/12/2026.

## As 3 empresas

Tudo é o mesmo sistema (DRC Global). Dentro dele existem 3 empresas. Cada uma tem seu próprio site, painel e dados — uma não enxerga os dados da outra.

| Empresa | O que é | Como a gente acessa |
|---|---|---|
| **Cardoso (barbearia)** | Empresa de demonstração que o Denis fez para mostrar o sistema | Site público: cardoso.drcglobal.online (sem login) |
| **Radar Pet** | Empresa de teste criada para o Vinícius | Painel: drcglobal.com.br (login com Google) + API com a chave de teste |
| **Mecânicos** | Empresa do mecânico que o Denis está prospectando | Painel: drcglobal.com.br/mecanicos + API com a **mesma** chave de teste |

## O que já foi testado

| Onde | O que foi testado | Resultado |
|---|---|---|
| Site da barbearia (Cardoso) | Navegação, agendamento, loja, preços, textos | **14 pontos** encontrados (relatório enviado ao Denis em 29/12) |
| API da Radar Pet — Smoke | Caminho feliz dos 10 endpoints | **18 de 18** passaram |
| API da Radar Pet — Negativos e Bordas | Validação, conflito de horário, cancelamento, limites | **33 de 35** passaram — 2 defeitos |
| API da Radar Pet — Parte 3 | Serviço, agendamento por nome, bordas de valores, consultas | **54 de 60** passaram — nenhum defeito novo |
| Painel da Radar Pet | Só foi aberto (telas Hoje e Profissionais) | Ainda não testado por dentro |
| Mecânicos (API) | Ordens de serviço: criar, consultar, mensagem, PATCH, fluxo de status, cancelar, consultas | **50 de 50** passaram — nenhum defeito |

**Total da API: 203 de 215 passaram.**

## Defeitos abertos (2 — já enviados ao Denis)

1. **A API aceita agendamento no passado** — criar um agendamento em 01/12 passou. O agendamento de teste ficou SCHEDULED e precisa ser cancelado.
2. **Availability com período invertido devolve 500** — devia ser 400. A mensagem de erro está certa ("Intervalo inválido."), só o status está errado.

## O que falta testar

- **API dos Mecânicos** — coleção pronta, é só rodar o Newman e me mandar o resultado.
- **Painel da Radar Pet por dentro** — Agenda, Serviços, Comandas, Caixa, Estoque, Relatórios, Meu site, Notificações. (Profissionais já visto: só o Vinícius; falta criar o 2º profissional.)
- **Painel dos Mecânicos por dentro** — criar uma ordem pelo formulário, ver se aparece na lista, testar os status.
- **Confirmar um agendamento no site da barbearia** — só fomos até o passo de dados, nunca confirmamos.
- **Pagamento real** — o Denis está liberando; é para depois, não agora.

## Próximos passos (nesta ordem)

1. ~~Rodar a Parte 4 (Mecânicos)~~ — feito em 29/12: 50 de 50.
2. Criar o 2º profissional no painel da Radar Pet (botão "+ Novo profissional") e rodar a Parte 3 de novo — destrava o teste de conflito entre profissionais.
3. Esperar o Denis corrigir os 2 defeitos e cancelar o agendamento do passado — depois rodar as 4 coleções de novo (regressão completa).
4. Testar o painel da Radar Pet por dentro (começando pela Agenda e pela Comanda).
5. Testar o painel dos Mecânicos por dentro — o Denis orientou que não precisa, mas o Vinícius decidiu testar mesmo assim (é portfólio, e não faz mal: dados de teste).
