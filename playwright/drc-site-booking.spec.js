// DRC Global — Site da barbearia (Cardoso) — Agendamento end-to-end
// Playwright (JavaScript). Roda no PC com:  npx playwright test drc-site-booking.spec.js --reporter=list --headed
// Se o Playwright ainda não estiver instalado na pasta:  npm i -D @playwright/test && npx playwright install chromium
//
// O teste usa os textos que o mapeamento do site mostrou (28/12/2026):
//   /agendar?e=dc-acai — 4 etapas: serviço → profissional → dia/horário → dados → Confirmar agendamento
//   Serviço: "Barba completa" (R$ 1,00) | Profissional: "Primeiro disponível"
//   Calendário: 14 dias, domingos pulados, horários de 30 em 30 min (09:00–18:30)
//   Dados: nome e WhatsApp obrigatórios | Total: R$ 1,00
//   Confirmação: tela "Horário marcado!" com os dados do agendamento
//
// Ritmo humano: pausa de 2s entre cada ação (o site carrega entre as etapas e
// ninguém clica tão rápido). Se algum seletor falhar, roda com --headed, vê onde
// travou e me manda o print que eu ajusto o seletor.

const { test, expect } = require('@playwright/test');

const BASE = 'https://cardoso.drcglobal.online';
const CLIENT = { name: 'TESTE Playwright', phone: '11999999992' };

// Dia alvo: 3 dias a partir de hoje (evita "hoje" e dá folga). Pula domingo.
function targetDay() {
  const d = new Date();
  d.setDate(d.getDate() + 3);
  if (d.getDay() === 0) d.setDate(d.getDate() + 1);
  return d;
}

test('SB-01 — confirma um agendamento e o horário some da agenda', async ({ page }) => {
  // O teste tem pausas de 2s entre as ações, então precisa de mais tempo que o padrão de 30s.
  test.setTimeout(120000);

  const day = targetDay();
  const dayNum = String(day.getDate());

  // Pausa de 2s entre as ações — ritmo humano, deixa a página carregar.
  const pause = () => page.waitForTimeout(2000);

  // Abre o agendamento direto na URL mapeada
  await page.goto(`${BASE}/agendar?e=dc-acai`);
  await pause();

  // Etapa 1 — serviço: Barba completa (o mais barato, R$ 1,00)
  await page.getByText('Barba completa').first().click();
  await pause();

  // Etapa 2 — profissional: Primeiro disponível
  await page.getByText('Primeiro disponível').first().click();
  await pause();

  // Etapa 3 — dia: o botão mostra dia da semana, número e mês (ex.: "SEX 1 jan"),
  // então o nome não é só o número — casa pelo número + mês, com fronteira de palavra.
  const month = day.toLocaleDateString('pt-BR', { month: 'short' }).slice(0, 3).toLowerCase();
  await page.getByRole('button', { name: new RegExp(`\\b${dayNum} ${month}`, 'i') }).first().click();
  await pause();

  // Etapa 3 — horário: primeiro horário disponível (formato HH:MM, pode ter ícone de relógio junto)
  const firstTime = page.getByRole('button', { name: /\d{2}:\d{2}/ }).first();
  await expect(firstTime).toBeVisible({ timeout: 10000 });
  const bookedTime = (await firstTime.textContent()).trim();
  await firstTime.click();
  await pause();

  // Etapa 4 — dados: nome e WhatsApp obrigatórios
  await page.getByLabel(/nome/i).fill(CLIENT.name);
  await page.getByLabel(/whatsapp/i).fill(CLIENT.phone);
  await pause();

  // O total tem que ser o do serviço (R$ 1,00), sem opcional marcado
  await expect(page.getByText('R$ 1,00').first()).toBeVisible();

  // Confirma
  await page.getByRole('button', { name: /confirmar agendamento/i }).click();
  await pause();

  // Tela de confirmação: "Horário marcado!" com os dados do agendamento.
  await expect(page.getByText(/horário marcado/i)).toBeVisible({ timeout: 15000 });

  // Segunda fase: o mesmo horário não pode mais estar disponível
  await page.goto(`${BASE}/agendar?e=dc-acai`);
  await pause();
  await page.getByText('Barba completa').first().click();
  await pause();
  await page.getByText('Primeiro disponível').first().click();
  await pause();
  await page.getByRole('button', { name: new RegExp(`\\b${dayNum} ${month}`, 'i') }).first().click();
  await pause();

  const sameTime = page.getByRole('button', { name: bookedTime, exact: true });
  const count = await sameTime.count();
  if (count > 0) {
    // Se o botão ainda existe, tem que estar desabilitado
    await expect(sameTime.first()).toBeDisabled();
  }
  // Se count === 0, o horário sumiu da lista — também é o comportamento esperado.
});
