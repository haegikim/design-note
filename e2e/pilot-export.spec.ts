import { expect, test } from '@playwright/test';

function uniqueEmail(prefix: string): string {
  return `${prefix}-${Date.now()}@example.com`;
}

test('export csv returns current user journal rows', async ({ request }) => {
  const email = uniqueEmail('export');
  const signup = await request.post('http://127.0.0.1:8000/auth/signup', {
    data: { email, password: 'E2Epass!123', full_name: 'Export User' },
  });
  expect(signup.ok()).toBeTruthy();
  const token = (await signup.json()).access_token as string;

  const created = await request.post('http://127.0.0.1:8000/journals/', {
    data: {
      entry_date: '2026-02-19T12:00:00',
      good_text: 'Strong affordance',
      bad_text: 'Low discoverability',
      proposed_change_text: 'Clarify labels',
      client_entry_id: `export-${Date.now()}`,
    },
    headers: { Authorization: `Bearer ${token}` },
  });
  expect(created.ok()).toBeTruthy();

  const exported = await request.get('http://127.0.0.1:8000/export/csv', {
    headers: { Authorization: `Bearer ${token}` },
  });
  expect(exported.ok()).toBeTruthy();
  const text = await exported.text();

  expect(text).toContain('good_text');
  expect(text).toContain('Strong affordance');
});

