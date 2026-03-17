import { test, expect } from '@playwright/test';

// Jaspr client-side apps need time to boot: load JS, connect to the API server,
// initialize session manager, then render the router. We wait for the login
// form to appear rather than relying on URL-based navigation.

const LOGIN_URL = '/login';

async function waitForLoginForm(page: import('@playwright/test').Page) {
  // The Jaspr app may take a while to boot on the first load.
  // Wait for the Sign In heading to appear, which means the Dart app has
  // loaded, connected to the server, and rendered the login page.
  await expect(page.locator('h2')).toHaveText('Sign In', { timeout: 60_000 });
}

test.describe('Login Page', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto(LOGIN_URL, { waitUntil: 'networkidle' });
    await waitForLoginForm(page);
  });

  test('shows the login form', async ({ page }) => {
    await expect(page.locator('h1')).toHaveText('IOX Relay Mini');
    await expect(page.locator('h2')).toHaveText('Sign In');
    await expect(page.locator('#username')).toBeVisible();
    await expect(page.locator('#password')).toBeVisible();
    await expect(page.getByRole('button', { name: 'Sign in' })).toBeVisible();
  });

  test('fails with invalid credentials', async ({ page }) => {
    await page.locator('#username').fill('wronguser');
    await page.locator('#password').fill('wrongpass');
    await page.getByRole('button', { name: 'Sign in' }).click();

    // Error message should appear
    await expect(page.locator('.text-red-700')).toBeVisible({ timeout: 10_000 });
    await expect(page.locator('.text-red-700')).toHaveText('Invalid username or password');

    // Should still show the login form
    await expect(page.locator('h2')).toHaveText('Sign In');
  });

  test('logs in with valid credentials', async ({ page }) => {
    await page.locator('#username').fill('admin');
    await page.locator('#password').fill('admin');
    await page.getByRole('button', { name: 'Sign in' }).click();

    // After successful login, the login form should disappear and
    // the dashboard should render (the login h2 "Sign In" is gone).
    await expect(page.locator('h2').filter({ hasText: 'Sign In' })).toBeHidden({ timeout: 15_000 });
  });

  test('logs in by pressing Enter in the password field', async ({ page }) => {
    await page.locator('#username').fill('admin');
    await page.locator('#password').fill('admin');
    await page.locator('#password').press('Enter');

    // After successful login, the login form should disappear.
    await expect(page.locator('h2').filter({ hasText: 'Sign In' })).toBeHidden({ timeout: 15_000 });
  });

  test('toggles password visibility', async ({ page }) => {
    await page.locator('#password').fill('secret');

    // Password should be hidden by default
    await expect(page.locator('#password')).toHaveAttribute('type', 'password');

    // Click the eye toggle button (sibling button in the password div.relative)
    await page.locator('.relative button').click();

    // Password should now be visible
    await expect(page.locator('#password')).toHaveAttribute('type', 'text');

    // Click again to hide
    await page.locator('.relative button').click();
    await expect(page.locator('#password')).toHaveAttribute('type', 'password');
  });
});
