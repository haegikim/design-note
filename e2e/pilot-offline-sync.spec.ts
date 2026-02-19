import { expect, test } from '@playwright/test';

function uniqueEmail(prefix: string): string {
  return `${prefix}-${Date.now()}@example.com`;
}

test('offline create attempt fails, online retry succeeds via API', async ({ request }) => {
  const email = uniqueEmail('offline');
  const signup = await request.post('http://127.0.0.1:8000/auth/signup', {
    data: { email, password: 'E2Epass!123', full_name: 'Offline User' },
  });
  expect(signup.ok()).toBeTruthy();
  const token = (await signup.json()).access_token as string;

  const offlinePayload = {
    entry_date: '2026-02-19T10:00:00',
    good_text: 'good',
    bad_text: 'bad',
    proposed_change_text: 'change',
  };

  let networkFailed = false;
  try {
    await request.post('http://127.0.0.1:65534/journals/', {
      data: offlinePayload,
      headers: { Authorization: `Bearer ${token}` },
      timeout: 1500,
    });
  } catch {
    networkFailed = true;
  }
  expect(networkFailed).toBeTruthy();

  const online = await request.post('http://127.0.0.1:8000/journals/', {
    data: {
      ...offlinePayload,
      client_entry_id: `offline-${Date.now()}`,
    },
    headers: { Authorization: `Bearer ${token}` },
  });

  expect(online.ok()).toBeTruthy();
  const body = await online.json();
  expect(body.status).toBe('submitted');
});

