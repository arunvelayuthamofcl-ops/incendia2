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

// ---------- Effects ----------

test('Netflix preview: resting on a module grows it and its Book button pre-fills the module', async ({ page, isMobile }) => {
  test.skip(isMobile, 'hover only exists with a mouse');
  await page.goto('/');
  const tile = page.locator('[data-tile]').nth(1);
  await tile.scrollIntoViewIfNeeded();
  await tile.hover();
  await expect(tile).toHaveClass(/is-peek/);
  await expect(page.locator('[data-tile]').nth(2)).toHaveClass(/is-after/); // neighbour steps aside
  await tile.locator('.poster__book').click();
  await expect(page.locator('#demo-dialog')).toBeVisible();
  await expect(page.locator('#demo-dialog input[name="note"]')).toHaveValue('Life-skills module: Digital Citizenship');
});

test('Netflix preview still works on every card after the row is scrolled sideways', async ({ page, isMobile }) => {
  test.skip(isMobile, 'hover only exists with a mouse');
  await page.setViewportSize({ width: 1920, height: 960 });
  await page.goto('/');
  const rail = page.locator('[data-rail] .rail').first();
  await rail.scrollIntoViewIfNeeded();
  const box = (await rail.boundingBox())!;
  await page.mouse.move(box.x + 200, box.y + box.height / 2);
  await page.mouse.wheel(1300, 0); // scroll the row, as with a trackpad
  await expect.poll(() => rail.evaluate((r) => r.scrollLeft)).toBeGreaterThan(1000);
  await page.mouse.move(5, 5);
  const tiles = page.locator('[data-rail] [data-tile]');
  let checked = 0;
  for (let i = 0; i < (await tiles.count()); i++) {
    const b = await tiles.nth(i).boundingBox();
    if (!b || b.x < box.x || b.x + b.width > box.x + box.width) continue; // only fully visible cards
    await page.mouse.move(b.x + b.width / 2, b.y + b.height / 2, { steps: 5 });
    await page.waitForTimeout(600); // a re-snap used to close the preview the moment it opened
    await expect(tiles.nth(i)).toHaveClass(/is-peek/);
    checked++;
  }
  expect(checked).toBeGreaterThan(3);
});

test('Notion side peek: module opens beside the cards, steps through modules, Escape closes', async ({ page, isMobile }) => {
  test.skip(isMobile, 'phones use a bottom sheet');
  await page.goto('/life-skills');
  await page.getByRole('button', { name: 'Financial Literacy' }).click();
  const peek = page.locator('#module-money');
  await expect(peek).toBeVisible();
  await expect(peek).toHaveClass(/is-side/);
  // Non-modal: the cards behind stay usable.
  await page.getByRole('button', { name: 'Public Speaking' }).click();
  await expect(page.locator('#module-speaking')).toBeVisible();
  await expect(peek).toBeHidden();
  await page.locator('#module-speaking').getByRole('button', { name: 'Next module' }).click();
  await expect(page.locator('#module-study')).toBeVisible();
  await page.keyboard.press('Escape');
  await expect(page.locator('dialog[open]')).toHaveCount(0);
});

test('module details open as a sheet on phones', async ({ page, isMobile }) => {
  test.skip(!isMobile, 'phone behaviour');
  await page.goto('/life-skills');
  await page.getByRole('button', { name: 'Financial Literacy' }).click();
  await expect(page.locator('#module-money')).toBeVisible();
  await expect(page.locator('#module-money')).not.toHaveClass(/is-side/);
});

test('class story: scrolling moves through the four steps and back', async ({ page }) => {
  await page.goto('/');
  const story = page.locator('[data-story]');
  for (const step of ['1', '2', '3', '4']) {
    await page.locator(`[data-story-step="${step}"]`).evaluate((el) => window.scrollBy(0, el.getBoundingClientRect().top - innerHeight * 0.4));
    await expect(story).toHaveAttribute('data-step', step);
  }
  await page.locator('[data-story-step="1"]').evaluate((el) => window.scrollBy(0, el.getBoundingClientRect().top - innerHeight * 0.4));
  await expect(story).toHaveAttribute('data-step', '1');
  await page.locator('[data-story-step="4"]').scrollIntoViewIfNeeded();
  await page.getByRole('button', { name: 'Watch a class like this, free' }).click();
  await expect(page.locator('#demo-dialog')).toBeVisible();
});

test('programme sub-menu: links jump to sections and light up; Book opens the form', async ({ page, isMobile }) => {
  await page.goto('/academics');
  const nav = page.locator('[data-subnav]');
  await nav.getByRole('link', { name: 'Fees' }).click();
  await expect(nav.getByRole('link', { name: 'Fees' })).toHaveAttribute('aria-current', 'true');
  await expect(page.locator('#fees')).toBeInViewport();
  if (!isMobile) {
    await nav.getByRole('button', { name: 'Book a demo' }).click();
    await expect(page.locator('#demo-dialog input[value="Academics"]')).toBeChecked();
  }
});

test('fee cards open a details panel; the Enquire button still messages directly', async ({ page, isMobile }) => {
  await stubWhatsApp(page);
  await page.goto('/admissions#fees');
  // Click the card itself (its price), not a button.
  await page.locator('.plan:has([data-open-dialog="plan-board-prep"])').click({ position: { x: 40, y: 150 } });
  const panel = page.locator('#plan-board-prep');
  await expect(panel).toBeVisible();
  await expect(panel).toContainText('About ₹6,000 a month');
  await expect(panel).toContainText('How joining works');
  if (!isMobile) await expect(panel).toHaveClass(/is-side/);
  await panel.getByRole('button', { name: 'Next plan' }).click();
  await expect(page.locator('#plan-ib')).toBeVisible();
  await page.locator('#plan-ib').getByRole('button', { name: 'Ask on WhatsApp' }).click();
  const msg = decode((await opened(page))[0]);
  expect(msg).toContain('IB Support plan');
  expect(msg).toContain('Ref: admissions · plan-ib');

  // Book from the panel pre-fills the plan in the demo form.
  await page.keyboard.press('Escape');
  await page.locator('.plan:has([data-open-dialog="plan-board-prep"])').click({ position: { x: 40, y: 150 } });
  await page.locator('#plan-board-prep').getByRole('button', { name: 'Book a free demo' }).click();
  await expect(page.locator('#demo-dialog')).toBeVisible();
  await expect(page.locator('#demo-dialog input[name="note"]')).toHaveValue('Plan: Board Prep');

  // The button on the card acts directly, without opening the panel.
  await page.keyboard.press('Escape');
  await page.locator('.plan').filter({ hasText: 'Full Pathway' }).getByRole('button', { name: 'Enquire' }).click();
  await expect(page.locator('#plan-full')).toBeHidden();
  expect(decode((await opened(page))[1])).toContain('Ref: admissions · fees');
});

test('every fee card on Academics and Life Skills opens its panel', async ({ page }) => {
  for (const [path, id] of [['/academics', 'board-prep'], ['/academics', 'ib'], ['/life-skills', 'life-skills']]) {
    await page.goto(`${path}#fee`);
    await page.locator(`[data-open-dialog="plan-${id}"]`).click();
    await expect(page.locator(`#plan-${id}`)).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(page.locator('dialog[open]')).toHaveCount(0);
  }
});

test('demo form message says which button it came from', async ({ page }) => {
  await stubWhatsApp(page);
  await page.goto('/academics');
  await page.locator('#boards').getByRole('button', { name: 'IB' }).first().click();
  const form = page.locator('#demo-dialog form');
  await form.getByLabel('Student’s name').fill('Ravi');
  await form.getByLabel('Grade').selectOption('Grade 11');
  await form.getByRole('button', { name: /WhatsApp/ }).click();
  expect(decode((await opened(page))[0])).toContain('Ref: academics · boards');
});

test('bottom bar on tablets matches the page', async ({ browser }) => {
  const page = await browser.newPage({ viewport: { width: 820, height: 1100 } });
  await page.goto('/life-skills');
  const bar = page.locator('.action-bar');
  await expect(bar).toBeVisible();
  await bar.getByRole('button', { name: 'Book a free demo' }).click();
  await expect(page.locator('#demo-dialog input[value="Life Skills"]')).toBeChecked();
  expect(decodeURIComponent(await bar.getByRole('link', { name: 'WhatsApp' }).getAttribute('href') ?? '')).toContain('about Life Skills');
  await page.close();
});


test('security headers are generated with a strict script policy', async () => {
  const { readFileSync } = await import('node:fs');
  const h = readFileSync('dist/_headers', 'utf8');
  expect(h).toMatch(/Content-Security-Policy: default-src 'self'; script-src 'self' 'sha256-/);
  expect(h).not.toContain("'unsafe-inline' https"); // scripts never allow unsafe-inline
  expect(h).not.toMatch(/script-src[^;]*unsafe-inline/);
  for (const name of ['Strict-Transport-Security', 'X-Content-Type-Options: nosniff', 'X-Frame-Options: DENY', "frame-ancestors 'none'", 'Referrer-Policy', 'Permissions-Policy']) {
    expect(h).toContain(name);
  }
});

test('pressing Enter in the fee chooser does not reload the page', async ({ page }) => {
  await page.goto('/admissions#find');
  await page.evaluate(() => ((window as any).__same = true));
  await page.locator('.chooser__form select, .chooser__form input').first().focus();
  await page.keyboard.press('Enter');
  await page.waitForTimeout(300);
  expect(await page.evaluate(() => (window as any).__same)).toBe(true);
});
