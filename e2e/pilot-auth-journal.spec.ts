import { expect, test } from '@playwright/test';

function uniqueEmail(prefix: string): string {
  return `${prefix}-${Date.now()}@example.com`;
}

test('signup then create journal entry from UI', async ({ page }) => {
  await page.goto('/');
  await expect(page.getByText('Sign In')).toBeVisible();

  await page.getByRole('button', { name: 'Create account' }).click();
  await expect(page.getByText('Sign Up')).toBeVisible();

  await page.getByLabel('Name').fill('E2E User');
  await page.getByLabel('Email').fill(uniqueEmail('pilot'));
  await page.getByLabel('Password').fill('E2Epass!123');
  await page.getByRole('button', { name: 'Create Account' }).click();

  await expect(page.getByText('New Journal Entry')).toBeVisible();
  await page.getByLabel('Good Points').fill('Clean visual hierarchy');
  await page.getByLabel('Bad Points').fill('CTA is too small');
  await page.getByLabel('Proposed Changes').fill('Increase CTA contrast and size');
  await page.getByRole('button', { name: 'Save Entry' }).click();

  await expect(page.getByText('Entry Saved!')).toBeVisible();
});

