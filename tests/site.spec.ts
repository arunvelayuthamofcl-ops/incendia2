import { test, expect, type Page } from '@playwright/test';

/** Records WhatsApp URLs instead of opening them. */
async function stubWhatsApp(page: Page) {
  await page.addInitScript(() => {
    (window as any).__opened = [];
    window.open = ((url: string) => {
      (window as any).__opened.push(url);
      return {} as Window;
    }) as typeof window.open;
  });
}
const opened = (page: Page) => page.evaluate(() => (window as any).__opened as string[]);
const decode = (url: string) => decodeURIComponent(new URL(url).searchParams.get('text') ?? '');

test('every page loads without errors', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (e) => errors.push(e.message));
  for (const path of ['/', '/academics', '/life-skills', '/career-guidance', '/admissions', '/about', '/contact', '/careers', '/faqs']) {
    const res = await page.goto(path);
    expect(res?.status(), path).toBe(200);
    await expect(page.locator('h1')).toBeVisible();
  }
  expect(errors).toEqual([]);
});

test('hero says what Incendia does and opens the demo form', async ({ page, isMobile }) => {
  await page.goto('/');
  await expect(page.locator('h1')).toHaveText(/Tuition that shows, not just tells/);
  await page.locator('.hero').getByRole('button', { name: 'Book a free demo class' }).click();
  await expect(page.locator('#demo-dialog')).toBeVisible();
  if (isMobile) await expect(page.locator('.action-bar')).toBeVisible();
});

test('demo form validates, then sends the answers to WhatsApp', async ({ page }) => {
  await stubWhatsApp(page);
  await page.goto('/contact');
  const form = page.locator('#demo form');
  await form.getByRole('button', { name: /WhatsApp/ }).click();
  await expect(form.getByText('Please enter the student’s name.')).toBeVisible();
  expect(await opened(page)).toEqual([]);

  await form.getByLabel('Student’s name').fill('Asha');
  await form.getByLabel('Grade').selectOption('Grade 10');
  await form.getByLabel('Board').selectOption('CBSE');
  await form.getByRole('checkbox', { name: 'Life Skills' }).check();
  await form.getByRole('button', { name: /WhatsApp/ }).click();

  const [url] = await opened(page);
  expect(url).toContain('https://wa.me/916361596877');
  const msg = decode(url);
  expect(msg).toContain('*Student:* Asha');
  expect(msg).toContain('*Grade:* Grade 10');
  expect(msg).toContain('*Board:* CBSE');
  expect(msg).toContain('Life Skills');
});

test('programme cards are clickable as a whole', async ({ page }) => {
  await page.goto('/');
  // Click the description text, not the title link: the whole card should navigate.
  const text = page.locator('.programme').first().locator('p').first();
  await text.scrollIntoViewIfNeeded();
  const box = (await text.boundingBox())!;
  await page.mouse.click(box.x + 10, box.y + box.height / 2);
  await expect(page).toHaveURL(/\/academics\/?$/);
});

test('life-skills module opens its details and books a demo', async ({ page }) => {
  await page.goto('/life-skills');
  await page.getByRole('button', { name: /Financial Literacy/ }).click();
  const dlg = page.locator('#module-money');
  await expect(dlg).toBeVisible();
  await expect(dlg.getByText('Spotting and avoiding scams')).toBeVisible();
  await dlg.getByRole('button', { name: 'Book a free demo' }).click();
  await expect(dlg).toBeHidden();
  await expect(page.locator('#demo-dialog')).toBeVisible();
  await expect(page.locator('#demo-dialog input[value="Life Skills"]')).toBeChecked();
});

test('chooser recommends a programme with a fee', async ({ page }) => {
  await page.goto('/#find');
  const chooser = page.locator('[data-chooser]');
  await chooser.getByRole('radio', { name: 'Grade 11' }).check();
  await chooser.getByRole('radio', { name: 'IB', exact: true }).check();
  await chooser.getByRole('radio', { name: 'Better marks' }).check();
  await expect(chooser.locator('.chooser__result')).toContainText('IB Support');
  await expect(chooser.locator('.chooser__result')).toContainText('₹24,000');
  await chooser.getByRole('radio', { name: 'Career clarity' }).check();
  await expect(chooser.locator('.chooser__result')).toContainText('Career Guidance');
});

test('careers form checks the mobile number and builds the message', async ({ page }) => {
  await stubWhatsApp(page);
  await page.goto('/careers');
  const form = page.locator('[data-careers-form]');
  await form.getByLabel('Full name').fill('Ravi Kumar');
  await form.getByLabel('Mobile number').fill('12345');
  await form.getByRole('button', { name: /WhatsApp/ }).click();
  await expect(form.getByText('Please enter a 10-digit mobile number.')).toBeVisible();
  await expect(form.getByText('Pick at least one subject.')).toBeVisible();

  await form.getByLabel('Mobile number').fill('+91 98765 43210');
  await form.getByRole('checkbox', { name: 'Physics' }).check();
  await form.getByRole('radio', { name: 'Yes' }).check();
  await form.getByRole('button', { name: /WhatsApp/ }).click();
  const msg = decode((await opened(page))[0]);
  expect(msg).toContain('*Mobile:* 9876543210');
  expect(msg).toContain('*Subjects:* Physics');
  expect(msg).toContain('*Offline Mon–Fri 6–9 PM:* Yes');
});

test('fee Enquire buttons open WhatsApp with the plan', async ({ page }) => {
  await stubWhatsApp(page);
  await page.goto('/admissions#fees');
  await page.locator('.plan').filter({ hasText: 'Full Pathway' }).getByRole('button', { name: 'Enquire' }).click();
  expect(decode((await opened(page))[0])).toContain('Full Pathway plan (₹42,000 for 6 months)');
});

test('mobile menu opens and closes', async ({ page, isMobile }) => {
  test.skip(!isMobile, 'menu button is mobile-only');
  await page.goto('/');
  await page.getByRole('button', { name: /menu/i }).first().click();
  await expect(page.locator('#menu')).toHaveAttribute('data-open', 'true');
  await page.keyboard.press('Escape');
  await expect(page.locator('#menu')).not.toHaveAttribute('data-open', 'true');
});

test('every "Book a free demo" button opens the demo form', async ({ page }) => {
  for (const path of ['/', '/academics', '/life-skills', '/career-guidance', '/admissions', '/about', '/faqs']) {
    await page.goto(path);
    const buttons = page.locator('button[data-demo]:visible');
    const n = await buttons.count();
    expect(n, path).toBeGreaterThan(0);
    for (let i = 0; i < n; i++) {
      await buttons.nth(i).click();
      await expect(page.locator('#demo-dialog'), `${path} button ${i}`).toBeVisible();
      await page.keyboard.press('Escape');
      await expect(page.locator('#demo-dialog')).toBeHidden();
    }
  }
});

test('demo form starts fresh each time and confirms after sending', async ({ page }) => {
  await stubWhatsApp(page);
  await page.goto('/');
  await page.locator('button[data-demo="Career Guidance"]').first().click();
  const dlg = page.locator('#demo-dialog');
  await expect(dlg.getByRole('checkbox', { name: 'Career Guidance' })).toBeChecked();
  await page.keyboard.press('Escape');

  await page.locator('.cta-band button[data-demo]').click();
  await expect(dlg.getByRole('checkbox', { name: 'Career Guidance' })).not.toBeChecked();

  await expect(dlg.getByRole('status')).toBeHidden();
  await dlg.getByLabel('Student’s name').fill('Asha');
  await dlg.getByLabel('Grade').selectOption('Grade 9');
  await dlg.getByRole('button', { name: /WhatsApp/ }).click();
  await expect(dlg.getByRole('status')).toContainText('Press Send');
});

test('home: the programme cards peek above the fold on a laptop screen', async ({ page, isMobile }) => {
  test.skip(isMobile, 'desktop layout only');
  await page.setViewportSize({ width: 1260, height: 620 });
  await page.goto('/');
  const top = await page.locator('.programme').first().evaluate((e) => e.getBoundingClientRect().top);
  expect(top).toBeLessThan(620 - 30);
  await expect(page.locator('.hero').getByRole('button', { name: 'Book a free demo class' })).toBeInViewport();
});
