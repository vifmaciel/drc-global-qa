# Relatório de testes — DRC Global (site da barbearia Cardoso)

**Testador:** Vinícius Fernandes Maciel
**Data do teste:** 28/12/2026 (relatório em 29/12/2026)
**Escopo:** site público da barbearia — https://cardoso.drcglobal.online — navegação e agendamento, sem login, nada enviado. Fluxo de agendamento navegado até a tela de dados, sem confirmar.
**Método:** somente leitura, como cliente final.

## Resumo

**14 pontos encontrados.** Os 4 primeiros são os urgentes — vale esconder do cliente antes de mostrar o site para qualquer pessoa.

## Pontos urgentes (esconder antes de mostrar)

### 1. Preço de teste visível — "Barba completa" por R$ 1,00
- **Onde:** lista de serviços, tabela de preços e total do resumo do agendamento.
- **O que acontece:** a barba completa custa R$ 1,00, enquanto os outros serviços custam R$ 34 a R$ 59. O total do agendamento também sai R$ 1,00.
- **Esperado:** o preço real do serviço.

### 2. Produto de teste na loja — "Tst"
- **Onde:** loja, produto "Tst", R$ 20,00.
- **O que acontece:** produto sem foto e sem nome real, com "1 unidades em estoque" (erro de concordância).
- **Esperado:** remover o produto de teste ou completar com foto, nome e "1 unidade".

### 3. Contato vazio
- **Onde:** rodapé — coluna "Contato" e "ONDE ESTAMOS".
- **O que acontece:** a coluna "Contato" só tem o título, sem telefone, WhatsApp, e-mail ou redes. "ONDE ESTAMOS" só diz "Endereço em atualização.", sem mapa nem endereço.
- **Esperado:** dados de contato e endereço (ou mapa) preenchidos.

### 4. Depoimentos genéricos
- **Onde:** seção de depoimentos.
- **O que acontece:** autores "Cliente2", "Cliente3", "Cliente4". Um deles cita "barboterapia" (toalha quente e hidratação), serviço que não está listado.
- **Esperado:** depoimentos com nomes reais e citando serviços que existem.

## Demais pontos

### 5. Carregamento lento e tela vazia
- **Onde:** navegação entre páginas e abertura do agendamento.
- **O que acontece:** vários segundos de tela preta "Carregando site..." a cada navegação; a página de agendamento abre em branco antes de renderizar.
- **Esperado:** carregamento rápido ou um indicador de progresso.

### 6. Duração inconsistente
- **Onde:** diferenciais da página inicial.
- **O que acontece:** o site promete "1 hora por cliente", mas os serviços duram 30, 40 ou 70 minutos.
- **Esperado:** texto coerente com as durações reais dos serviços.

### 7. Imagens desencontradas na loja
- **Onde:** loja — Balm pós-barba e Óleo para barba.
- **O que acontece:** a foto do Balm parece skincare; a do Óleo mostra secador e tesouras.
- **Esperado:** a foto de cada produto.

### 8. Erros de espaçamento
- **Onde:** seção do aplicativo e botões da equipe.
- **O que acontece:** "Instale aCardosona tela inicial do seu celular"; botões "Agendar comLucas" e "Agendar comRafael".
- **Esperado:** espaços corretos entre as palavras.

### 9. Âncoras escondidas atrás do cabeçalho fixo
- **Onde:** menu — ao clicar em "Loja".
- **O que acontece:** o título da seção fica parcialmente escondido atrás do cabeçalho.
- **Esperado:** a âncora parar com margem abaixo do cabeçalho.

### 10. Carrinho sem resposta
- **Onde:** botão "Abrir loja" com o carrinho vazio.
- **O que acontece:** clicar não abre gaveta, painel ou mensagem visível.
- **Esperado:** abrir a loja vazia ou avisar que o carrinho está vazio.

### 11. Promoções sem validade
- **Onde:** seção de promoções.
- **O que acontece:** "TEMPO LIMITADO" sem dizer até quando a promoção vale.
- **Esperado:** validade visível na promoção.

### 12. Preços ambíguos
- **Onde:** serviços e tabela de preços.
- **O que acontece:** preço promocional e preço riscado lado a lado, sem rótulo ("por"/"de"); a tabela repete os dois valores sem explicar qual vale.
- **Esperado:** rótulos claros indicando qual é o preço atual.

### 13. Identidade inconsistente
- **Onde:** título da aba do navegador e dados internos.
- **O que acontece:** a aba diz "Gestão para clínicas e estúdios", mas todo o conteúdo é de barbearia; o identificador interno da empresa é "dc-acai", diferente do nome Cardoso exibido.
- **Esperado:** título e dados coerentes com o negócio exibido.

### 14. Domingos ausentes sem explicação
- **Onde:** calendário do agendamento e página inicial.
- **O que acontece:** o calendário pula os domingos (3 e 10 de janeiro), mas a página inicial não explica que a barbearia não abre aos domingos.
- **Esperado:** aviso de funcionamento informando que domingo é fechado.

## O que já está certo

- Fluxo de agendamento em 4 etapas funciona (serviço → profissional → dia/horário → dados).
- Calendário mostra os horários disponíveis; dia sem horários exibe "Nenhum horário disponível neste dia".
- Tela de dados pede nome e WhatsApp como obrigatórios; o total confere com o serviço escolhido.
- Tabela de preços exibe o nome do serviço em todas as linhas (verificado na renderização visual).

## Próximos passos

1. Denis corrige os pontos acima.
2. Vinícius retesta cada ponto corrigido.
3. Testes do painel da empresa e do Painel Mecânicos, quando o acesso estiver liberado (até 05/01/2027).
