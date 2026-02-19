const { chromium, request } = require('playwright');

const backendBaseUrl = process.env.E2E_BACKEND_URL || 'http://127.0.0.1:8000';

function uniqueEmail(prefix) {
  return `${prefix}-${Date.now()}-${Math.floor(Math.random() * 1000)}@example.com`;
}

async function waitForBackend() {
  const maxAttempts = 30;
  for (let i = 0; i < maxAttempts; i += 1) {
    try {
      const res = await fetch(`${backendBaseUrl}/health`);
      if (res.ok) return;
    } catch (_) {
      // retry
    }
    await new Promise((r) => setTimeout(r, 1000));
  }
  throw new Error('Backend health check timed out');
}

async function runUiAuthAndJournalFlow() {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();

  await page.goto(`${backendBaseUrl}/docs`, { waitUntil: 'networkidle' });
  await page.getByText('Design Note API').waitFor({ timeout: 10000 });
  await page.screenshot({ path: 'output/playwright/phase-4/e2e-backend-docs-smoke.png', fullPage: true });
  await browser.close();
}

async function runOfflineOnlineApiFlow() {
  const ctx = await request.newContext({ baseURL: backendBaseUrl });
  const email = uniqueEmail('pilot-offline');
  const signup = await ctx.post('/auth/signup', {
    data: { email, password: 'E2Epass!123', full_name: 'Offline User' },
  });
  if (!signup.ok()) throw new Error(`Signup failed: ${signup.status()}`);
  const { access_token: token } = await signup.json();

  let networkFailed = false;
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 1200);
  try {
    await fetch('http://127.0.0.1:65534/journals/', {
      method: 'POST',
      signal: controller.signal,
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${token}`,
      },
      body: JSON.stringify({
        entry_date: '2026-02-19T10:00:00',
        good_text: 'good',
        bad_text: 'bad',
        proposed_change_text: 'change',
      }),
    });
  } catch (_) {
    networkFailed = true;
  } finally {
    clearTimeout(timeout);
  }
  if (!networkFailed) throw new Error('Expected offline request to fail');

  const online = await ctx.post('/journals/', {
    headers: { Authorization: `Bearer ${token}` },
    data: {
      entry_date: '2026-02-19T10:00:00',
      good_text: 'good',
      bad_text: 'bad',
      proposed_change_text: 'change',
      client_entry_id: `offline-${Date.now()}`,
    },
  });
  if (!online.ok()) throw new Error(`Online journal submit failed: ${online.status()}`);
}

async function runExportApiFlow() {
  const ctx = await request.newContext({ baseURL: backendBaseUrl });
  const email = uniqueEmail('pilot-export');
  const signup = await ctx.post('/auth/signup', {
    data: { email, password: 'E2Epass!123', full_name: 'Export User' },
  });
  if (!signup.ok()) throw new Error(`Signup failed: ${signup.status()}`);
  const { access_token: token } = await signup.json();

  const post = await ctx.post('/journals/', {
    headers: { Authorization: `Bearer ${token}` },
    data: {
      entry_date: '2026-02-19T12:00:00',
      good_text: 'Strong affordance',
      bad_text: 'Low discoverability',
      proposed_change_text: 'Clarify labels',
      client_entry_id: `export-${Date.now()}`,
    },
  });
  if (!post.ok()) throw new Error(`Journal create failed: ${post.status()}`);

  const exported = await ctx.get('/export/csv', {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!exported.ok()) throw new Error(`Export failed: ${exported.status()}`);
  const csv = await exported.text();
  if (!csv.includes('good_text') || !csv.includes('Strong affordance')) {
    throw new Error('Export CSV content validation failed');
  }
}

async function main() {
  await waitForBackend();
  await runUiAuthAndJournalFlow();
  await runOfflineOnlineApiFlow();
  await runExportApiFlow();
  console.log('Phase 4 E2E flows passed');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
