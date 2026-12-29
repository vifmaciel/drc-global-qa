# Esqueleto — Próximo escopo: testes manuais dos painéis e do site DRC

**Regra deste escopo (a lição do 29/12): esqueleto primeiro, execução depois.**
Nenhum cenário é executado sem ter, antes: objetivo, pré-condições (o que precisa existir e com quais dados), critério de aceite (o que prova que passou) e limpeza. Se uma pré-condição não estiver cumprida, o cenário não começa — ele volta para preparação.

**Como executar:** um cenário por vez, à mão, no navegador. Anotar ao lado: passou / falhou + print se falhar. Só dados TESTE. Nada de dado real.

---

## 1. Mapa do que já foi testado (29/12/2026)

### API — regressão completa: 211/216
| Coleção | Resultado |
|---|---|
| Smoke | 19/19 |
| Negativos e Bordas (v2) | 35/35 |
| Parte 3 — Serviços, Nome e Bordas | 55/60 |
| Parte 4 — Mecânicos | 50/50 |
| Parte 5 — Integração e Bordas Finais | 52/52 |

- **Confirmado funcionando:** as 5 correções do Denis (disponibilidade após agendar, passado → 400, lista por cliente, busca por telefone, período invertido → 400).
- **Defeito real aberto:** CT-API-29 — o conflito é por empresa, não por profissional (dois profissionais não conseguem atender no mesmo horário; erro 409 "ocupado nesta empresa").
- **Achado aberto:** CT-API-22 — agendamento com `serviceId` não traz `durationMin` na resposta.
- **Corrigido (era erro do teste, não da API):** CT-API-48 — o teste procurava o horário errado.

### Site da barbearia (cardoso.drcglobal.online)
- **Relatório de 14 pontos** enviado ao Denis em 29/12.
- **SB-01 (Playwright, automatizado): PASSOU** — agendou 14:00 e 15:00 em 01/01/2027 e confirmou que os horários somem da lista depois de agendados.

### Painéis — mapeados, mas NÃO testados manualmente ainda
- Painel Radar Pet: menu, Hoje, Agenda, Profissionais (2 profissionais: Vinícius Fernandes e Alex teste), Serviços, Meu site, Notificações.
- Painel Mecânicos: formulário "Nova ordem", "Hoje na oficina", "Clientes sumidos".
- **Falta executar:** PA-01 a PA-08, PM-01 a PM-06, SB-02, SB-03 (abaixo).

### Dados de teste que já existem
- Clientes TESTE (API, EMAIL, REUSO, NOME, Painel), profissionais Vinícius e Alex teste, serviço Avaliação (R$ 120, 45 min).
- Agendamento TESTE de 01/12/2026 09:00: **cancelado** (confirmado no painel).
- Ordens Mecânicos de teste: 1 ENTREGUE (fica no histórico), demais canceladas.

---

## 2. Esqueleto dos cenários (executar nesta ordem)

### Painel da Radar Pet — drcglobal.com.br

#### PA-01 — Agendamento criado no painel aparece na API
- **Objetivo:** provar que painel e API enxergam o mesmo dado.
- **Pré-condições:** painel aberto na Agenda; cliente TESTE API existe; profissional Vinícius Fernandes existe; serviço Avaliação existe.
- **Critério de aceite:** o agendamento aparece na Agenda do painel E no `GET /appointments?clientId={{clientId}}` com os mesmos dados.
- **Passos:** Agenda → Novo agendamento → cliente TESTE API, profissional Vinícius Fernandes, serviço Avaliação, 05/01/2027 10:00 → Salvar.
- **Limpeza:** cancelar o agendamento (painel ou API).

#### PA-02 — Agendamento criado na API aparece no painel
- **Objetivo:** o caminho inverso do PA-01.
- **Pré-condições:** chave de teste válida; cliente TESTE API existe.
- **Critério de aceite:** o agendamento criado pela API aparece na Agenda do painel com cliente, hora e serviço certos.
- **Passos:** `POST /appointments` (06/01/2027 10:00, cliente TESTE API) → abrir a Agenda no painel.
- **Limpeza:** cancelar pela API.

#### PA-03 — Comanda completa
- **Objetivo:** testar o fluxo de atendimento e pagamento.
- **Pré-condições:** cliente TESTE API existe; serviço Avaliação existe; caixa aberto (ver PA-04 se não estiver).
- **Critério de aceite:** a comanda fecha, o valor vai para o Caixa e o estoque baixa (se houver produto com estoque).
- **Passos:** Nova comanda → cliente TESTE API → lançar Avaliação → receber (dinheiro) → fechar.
- **Anotar:** o caixa precisou estar aberto? O que aconteceu tentando receber com o caixa fechado?

#### PA-04 — Caixa do dia
- **Objetivo:** abrir e fechar o caixa.
- **Pré-condições:** painel aberto na tela Hoje; caixa fechado no início.
- **Critério de aceite:** com o caixa fechado, o painel avisa que pagamentos em espécie não podem ser registrados.
- **Passos:** Hoje → "Abrir caixa" → registrar um pagamento em espécie (pode ser o da PA-03) → fechar o caixa.

#### PA-05 — Serviço TESTE criado no painel aparece na API
- **Objetivo:** provar que o cadastro do painel alimenta a API.
- **Pré-condições:** painel aberto em Serviços.
- **Critério de aceite:** o serviço "TESTE Serviço" aparece no `GET /services` com preço R$ 50,00 e duração 30 min.
- **Passos:** Serviços → Novo serviço → nome "TESTE Serviço", preço R$ 50,00, duração 30 min → Salvar → `GET /services`.

#### PA-06 — Cliente TESTE criado no painel aparece na API
- **Objetivo:** mesmo que PA-05, para clientes.
- **Pré-condições:** painel aberto em Clientes.
- **Critério de aceite:** o cliente aparece no `GET /clients?search=TESTE Painel`; criar de novo com o mesmo telefone reutiliza (não duplica).
- **Passos:** Clientes → Novo cliente → nome "TESTE Painel", telefone 11999999994 → Salvar → `GET /clients?search=TESTE Painel` → criar de novo com o mesmo telefone.

#### PA-07 — Meu site (site público da Radar Pet)
- **Objetivo:** ver se a Radar Pet tem site público como a barbearia.
- **Pré-condições:** painel aberto; menu "Meu site" visível.
- **Critério de aceite:** anotar o que aparece (endereço do site, se mostra serviços, agenda e loja — ou se está vazio). Não há "passou/falhou" aqui: é mapeamento.
- **Passos:** clicar em "Meu site" no menu → abrir o link.

#### PA-08 — Notificações
- **Objetivo:** ver se o sistema notifica.
- **Pré-condições:** existe um agendamento para hoje/amanhã (criar um se não houver).
- **Critério de aceite:** anotar se aparece alguma notificação do agendamento (e qual). Mapeamento, não passa/falha.
- **Passos:** criar um agendamento para hoje/amanhã → abrir "Notificações".

### Painel dos Mecânicos — drcglobal.com.br/mecanicos

#### PM-01 — Ordem criada no formulário aparece na API
- **Objetivo:** provar que o formulário alimenta a API.
- **Pré-condições:** painel dos Mecânicos aberto; formulário "Nova ordem" visível.
- **Critério de aceite:** a ordem aparece em "Hoje na oficina" E no `GET /workshop/orders?search=TESTE Painel`.
- **Passos:** preencher (cliente TESTE Painel, WhatsApp 11999999999, veículo TESTE Modelo, ano 2020, placa TST0A04, Revisão completa, 07/01/2027 10:00, sintoma "TESTE painel") → "Salvar na oficina" → `GET /workshop/orders?search=TESTE Painel`.
- **Limpeza:** cancelar a ordem pela API.

#### PM-02 — Ordem criada na API aparece no painel
- **Objetivo:** o caminho inverso do PM-01.
- **Pré-condições:** chave de teste válida; painel dos Mecânicos aberto.
- **Critério de aceite:** a ordem aparece em "Hoje na oficina".
- **Passos:** `POST /workshop/orders` (cliente TESTE API 4, placa TST0A05, 07/01/2027) → recarregar o painel.
- **Limpeza:** cancelar pela API.

#### PM-03 — Status mudado no painel reflete na API (e o contrário)
- **Objetivo:** provar que os dois lados enxergam o mesmo status.
- **Pré-condições:** existe uma ordem de teste (criar pela API se não houver); o painel tem controle de status na lista (verificar antes — se não houver, o cenário vira mapeamento).
- **Critério de aceite:** o status é o mesmo nos dois lados, nas duas direções.
- **Passos:** criar ordem pela API → mudar o status no painel → consultar pela API → mudar pela API (PATCH para "aprovada") → recarregar o painel.

#### PM-04 — Placa vazia e total no formulário
- **Objetivo:** testar os campos opcionais e o cálculo do formulário.
- **Pré-condições:** painel dos Mecânicos aberto.
- **Critério de aceite:** salva sem placa; o "Total estimado" mostra R$ 150,00 sozinho (peças R$ 100 + mão de obra R$ 50).
- **Passos:** criar ordem deixando a placa vazia → peças R$ 100,00, mão de obra R$ 50,00 → ver o "Total estimado" antes de salvar → salvar.

#### PM-05 — Busca no painel
- **Objetivo:** testar o campo "Buscar cliente, placa, veículo...".
- **Pré-condições:** existem ordens TESTE criadas (PM-01/PM-02).
- **Critério de aceite:** a busca filtra e mostra só as ordens correspondentes.
- **Passos:** buscar por "TST0A00" (placa), depois por "TESTE" (nome).

#### PM-06 — Clientes sumidos
- **Objetivo:** ver o que a seção mostra.
- **Pré-condições:** painel dos Mecânicos aberto.
- **Critério de aceite:** anotar o que aparece (lista vazia? clientes sem ordem há 60 dias?). Mapeamento.
- **Passos:** rolar até "Clientes sumidos" e ler o que aparece.

### Site da barbearia — cardoso.drcglobal.online

#### SB-01 — Confirmar um agendamento até o fim ✅ FEITO (Playwright, passou)
- Agendou 14:00 e 15:00 em 01/01/2027 e confirmou que os horários somem da lista. Não precisa repetir à mão.

#### SB-02 — Carrinho da loja
- **Objetivo:** testar a loja sem pagar nada.
- **Pré-condições:** site aberto; loja visível.
- **Critério de aceite:** o total soma certo; remover zera; carrinho vazio não quebra nada.
- **Passos:** adicionar um produto ao carrinho → ver o total → remover → tentar abrir a loja com o carrinho vazio.
- **Anotar:** o ponto 8 dos 14 dizia que o carrinho vazio não dá resposta visível — ver se continua assim.

#### SB-03 — Produtos opcionais no agendamento
- **Objetivo:** ver se o produto opcional muda o total.
- **Pré-condições:** site aberto; serviço "Barba completa" (R$ 1,00) e produto "Óleo" (R$ 10,00) visíveis.
- **Critério de aceite:** anotar o total com e sem o produto. Não confirmar o agendamento.
- **Passos:** começar um agendamento (Barba completa) → no passo de dados, adicionar o produto "Óleo" → ver o total antes de confirmar.

---

## 3. Ordem de execução e regras

1. PA-01 → PA-02 → PA-05 → PA-06 (integração painel ↔ API primeiro).
2. PA-03 → PA-04 (comanda e caixa, dependem do caixa aberto).
3. PA-07 → PA-08 (mapeamento: site e notificações).
4. PM-01 → PM-02 → PM-03 → PM-04 → PM-05 → PM-06 (Mecânicos).
5. SB-02 → SB-03 (site; SB-01 já feito).

- Um cenário por vez; se um falhar, anotar e seguir para o próximo (não travar a sessão).
- Ao final: relatório dos manuais para o Denis (mesmo formato do de API).
