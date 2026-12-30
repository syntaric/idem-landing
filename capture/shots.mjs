// Takes the console screenshots of the landing page from the capture stack, at twice the size they are shown at.
// Run it once, right after feed.sh on a fresh stack: what an administrator looks at is audited, so every run adds
// rows to the top of the audit list, which is one of the shots.
//
//   docker compose -p idem-landing-capture up -d --wait && ./feed.sh && node shots.mjs
//
// Playwright is borrowed from the Idem repository, which has it for the tests of the console. IDEM_REPO is where
// that repository is (default: next to this one), SHOTS_DIR where the images go (default: ../images/console),
// CHROMIUM a browser to use instead of the one Playwright installed.
import { existsSync, mkdirSync, readdirSync } from 'node:fs';
import { createRequire } from 'node:module';
import { homedir } from 'node:os';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const frontend = resolve(process.env.IDEM_REPO ?? resolve(here, '../../idem'), 'src/main/frontend');
const { chromium } = createRequire(resolve(frontend, 'package.json'))('playwright');
const BASE = 'http://localhost:18080';
const OUT = resolve(process.env.SHOTS_DIR ?? resolve(here, '../images/console'));
mkdirSync(OUT, { recursive: true });

// The browser on disk can be older than the one this version of Playwright asks for. A screenshot doesn't care.
function installedBrowser() {
  const cache = resolve(homedir(), '.cache/ms-playwright');
  if (!existsSync(cache)) return undefined;
  const newest = readdirSync(cache).filter((name) => name.startsWith('chromium_headless_shell-')).sort().at(-1);
  return newest && resolve(cache, newest, 'chrome-headless-shell-linux64/chrome-headless-shell');
}

const browser = await chromium.launch({ executablePath: process.env.CHROMIUM ?? installedBrowser() });
const context = await browser.newContext({
  viewport: { width: 1280, height: 880 },
  deviceScaleFactor: 2,
  locale: 'en-GB',
  timezoneId: 'UTC',
  colorScheme: 'light',
});
const page = await context.newPage();
page.setDefaultTimeout(30_000);

async function settle() {
  await page.waitForLoadState('networkidle').catch(() => {});
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(800);
}

async function shot(name, options = {}) {
  // away from whatever was clicked last, which would be shown as hovered
  await page.mouse.move(0, 0);
  await settle();
  await page.screenshot({ path: resolve(OUT, name), animations: 'disabled', ...options });
  console.log('wrote', name);
}

/** The content next to the sidebar, from the top of the window down: the same piece of every screen. */
async function content(height) {
  const main = await page.locator('main').boundingBox();
  return { x: main.x, y: 0, width: main.width, height };
}

try {
  await page.goto(`${BASE}/ui/`);
  await page.locator('#username').fill('m.peeters');
  await page.locator('#password').fill('capture');
  await page.locator('#kc-login').click();
  await page.getByRole('heading', { name: 'Overview' }).waitFor();

  // 1. The first look: the records of one person, and why they are linked
  await page.getByRole('link', { name: 'Patients', exact: true }).click();
  await page.getByRole('searchbox', { name: /^Name, identifier/ }).fill('A-104522');
  await page.getByRole('row', { name: 'A-104522' }).getByRole('link', { name: 'Anna Jansen', exact: true }).click();
  await page.getByText('3 records make up this person').waitFor();
  await shot('person.png');

  // 2. and 3. The two windows of the dark section, which have the same size. The audit comes first, so that the
  // rows above the clients' transactions are the search and the patient that were just opened.
  await page.getByRole('link', { name: 'Audit', exact: true }).click();
  await page.getByRole('heading', { name: 'Audit', level: 1 }).waitFor();
  await page.getByRole('row', { name: /Refused/ }).waitFor();
  await settle();
  // down to the line below the last row that is whole
  const rows = await page.getByRole('row').evaluateAll((all) => all.map((row) => row.getBoundingClientRect().bottom));
  const height = Math.round(rows.filter((bottom) => bottom <= 500).at(-1));
  await shot('audit.png', { clip: await content(height) });

  await page.getByRole('link', { name: 'To review', exact: true }).click();
  await page.getByRole('button', { name: 'Look now' }).click();
  await page.getByText('Possible duplicates').waitFor();
  await shot('review.png', { clip: await content(height) });

  // 4. The card about release rules: what two clients are told about the same patient. The window is narrow, so
  // that the two answers are below each other and the text is as large on the page as the text around it.
  await page.setViewportSize({ width: 560, height: 1400 });
  await page.goto(`${BASE}/ui/try`);
  await page.getByLabel('As client').fill('record-viewer');
  await page.getByLabel('Compare with').fill('clinic-c');
  await page.getByRole('combobox', { name: 'Domain', exact: true }).selectOption({ label: 'Hospital A' });
  await page.getByLabel('Identifier', { exact: true }).fill('A-104522');
  await page.getByRole('button', { name: 'Send' }).click();
  const first = page.locator('section', { has: page.getByRole('heading', { name: 'record-viewer' }) });
  const second = page.locator('section', { has: page.getByRole('heading', { name: 'clinic-c' }) });
  await second.waitFor();
  await second.scrollIntoViewIfNeeded();
  await settle();
  const top = await first.boundingBox();
  const bottom = await second.boundingBox();
  const margin = 14;
  await shot('try-it-out.png', {
    clip: {
      x: top.x - margin,
      y: top.y - margin,
      width: top.width + 2 * margin,
      height: bottom.y + bottom.height - top.y + 2 * margin,
    },
  });
} finally {
  await browser.close();
}
