import { test, expect, type Page } from '@playwright/test';

/**
 * End-to-end tests for the IOX Relay Mini webapp.
 *
 * Prerequisites:
 *   - Jaspr dev server running at localhost:8080  (jaspr serve)
 *   - Device reachable at the IP configured in api_client.dart
 *
 * Run:
 *   npx playwright test
 *   IOX_URL=http://localhost:8080 npx playwright test --headed
 */

// The embedded device is slow — give it plenty of time
test.setTimeout(60_000);

// ── Helper: login and wait for dashboard sidebar ──────────────────────────

async function login(page: Page) {
  await page.goto('/login');
  await page.waitForSelector('#username', { timeout: 15_000 });
  await page.fill('#username', 'admin');
  await page.fill('#password', 'admin');
  await page.click('button:has-text("Sign in")');
  // Wait for sidebar to appear (confirms we're on the dashboard)
  await expect(page.locator('#sidebar')).toBeVisible({ timeout: 30_000 });
}

async function loginAndWaitForRelays(page: Page) {
  await login(page);
  // Wait for relay cards to actually load (not just "Loading relays...")
  await expect(page.locator('text=Relay 1')).toBeVisible({ timeout: 45_000 });
}

// ── Login ──────────────────────────────────────────────────────────────────

test.describe('Login', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/login');
    await page.waitForSelector('#username', { timeout: 15_000 });
  });

  test('shows login form', async ({ page }) => {
    await expect(page.locator('#username')).toBeVisible();
    await expect(page.locator('#password')).toBeVisible();
    await expect(page.locator('button:has-text("Sign in")')).toBeVisible();
  });

  test('rejects bad credentials', async ({ page }) => {
    await page.fill('#username', 'admin');
    await page.fill('#password', 'wrongpassword');
    await page.click('button:has-text("Sign in")');
    // Error message appears in a red container with class text-red-700,
    // OR the Sign in button remains visible (login stays on same page)
    const errorOrStillOnLogin = page.locator('.text-red-700, .bg-red-50');
    await expect(errorOrStillOnLogin).toBeVisible({ timeout: 30_000 });
  });

  test('logs in with admin/admin and redirects to dashboard', async ({ page }) => {
    await page.fill('#username', 'admin');
    await page.fill('#password', 'admin');
    await page.click('button:has-text("Sign in")');
    await expect(page.locator('#sidebar')).toBeVisible({ timeout: 30_000 });
  });
});

// ── Dashboard & Relay Cards ────────────────────────────────────────────────

test.describe('Dashboard', () => {
  test.beforeEach(async ({ page }) => {
    await loginAndWaitForRelays(page);
  });

  test('shows relay cards with names', async ({ page }) => {
    await expect(page.locator('text=Relay 1')).toBeVisible();
    await expect(page.locator('text=Relay 2')).toBeVisible();
    await expect(page.locator('text=Relay 3')).toBeVisible();
    await expect(page.locator('text=Relay 4')).toBeVisible();
  });

  test('shows system uptime', async ({ page }) => {
    await expect(page.locator('text=System Uptime')).toBeVisible({ timeout: 10_000 });
  });

  test('shows active rules count', async ({ page }) => {
    await expect(page.locator('text=Active Rules')).toBeVisible({ timeout: 10_000 });
  });

  test('relay cards have cycle buttons (default config)', async ({ page }) => {
    // showCycleOption defaults to true, so cycle buttons should be visible
    const cycleBtn = page.locator('#relay-1-cycle');
    await expect(cycleBtn).toBeVisible({ timeout: 10_000 });
  });
});

// ── Relay Actions ──────────────────────────────────────────────────────────

test.describe('Relay Actions', () => {
  test.beforeEach(async ({ page }) => {
    await loginAndWaitForRelays(page);
  });

  test('cycle relay 1 with reason', async ({ page }) => {
    const cycleBtn = page.locator('#relay-1-cycle');
    await expect(cycleBtn).toBeVisible({ timeout: 10_000 });
    await cycleBtn.click();

    // Reason dialog (identified by data-relay + data-action attributes)
    const dialog = page.locator('[data-relay="1"][data-action="cycle"]');
    await expect(dialog).toBeVisible({ timeout: 5_000 });

    await page.fill('textarea', 'Playwright test - cycle');
    await page.locator('button:has-text("Cycle Relay")').click();

    // Dialog should close
    await expect(dialog).not.toBeVisible({ timeout: 10_000 });
  });

  test('cancel reason dialog', async ({ page }) => {
    const cycleBtn = page.locator('#relay-1-cycle');
    await expect(cycleBtn).toBeVisible({ timeout: 10_000 });
    await cycleBtn.click();

    const dialog = page.locator('[data-relay="1"][data-action="cycle"]');
    await expect(dialog).toBeVisible({ timeout: 5_000 });

    await page.locator('button:has-text("Cancel")').click();
    await expect(dialog).not.toBeVisible({ timeout: 5_000 });
  });
});

// ── Relay Settings Page ────────────────────────────────────────────────────

test.describe('Relay Settings', () => {
  test.beforeEach(async ({ page }) => {
    await loginAndWaitForRelays(page);
  });

  test('navigate to relay 1 settings and back', async ({ page }) => {
    // Click settings gear (title="Relay Settings") on first card
    const settingsBtn = page.locator('button[title="Relay Settings"]').first();
    await expect(settingsBtn).toBeVisible({ timeout: 10_000 });
    await settingsBtn.click();

    // Should show relay name input
    await expect(page.locator('#relayNameField')).toBeVisible({ timeout: 15_000 });
    await expect(page.locator('#relayNameField')).toHaveValue('Relay 1');

    // Navigate back via sidebar
    await page.locator('#sidebar a:has-text("Dashboard")').click();
    await expect(page.locator('text=Relay 1')).toBeVisible({ timeout: 30_000 });
  });

  test('update relay name and restore', async ({ page }) => {
    const settingsBtn = page.locator('button[title="Relay Settings"]').first();
    await settingsBtn.click();
    await expect(page.locator('#relayNameField')).toBeVisible({ timeout: 15_000 });

    await page.locator('#relayNameField').fill('PW Test Relay');
    await page.locator('button:has-text("Save Settings")').click();
    await page.waitForTimeout(2_000);

    // Go home and verify name changed
    await page.locator('#sidebar a:has-text("Dashboard")').click();
    await expect(page.locator('text=PW Test Relay')).toBeVisible({ timeout: 30_000 });

    // Restore original name
    await page.locator('button[title="Relay Settings"]').first().click();
    await expect(page.locator('#relayNameField')).toBeVisible({ timeout: 15_000 });
    await page.locator('#relayNameField').fill('Relay 1');
    await page.locator('button:has-text("Save Settings")').click();
    await page.waitForTimeout(2_000);
  });

  test('display options checkboxes are present', async ({ page }) => {
    const settingsBtn = page.locator('button[title="Relay Settings"]').first();
    await settingsBtn.click();
    await expect(page.locator('#showOnHomeScreen')).toBeVisible({ timeout: 15_000 });
    await expect(page.locator('#showCycle')).toBeVisible();
    await expect(page.locator('#showOnOffOption')).toBeVisible();
  });
});

// ── Navigation ─────────────────────────────────────────────────────────────

test.describe('Navigation', () => {
  test.beforeEach(async ({ page }) => {
    await login(page);
  });

  test('sidebar navigation works', async ({ page }) => {
    // Event History
    await page.locator('#sidebar a:has-text("Event History")').click();
    await expect(page).toHaveURL(/event-history/, { timeout: 10_000 });

    // Settings
    await page.locator('#sidebar a:has-text("Settings")').click();
    await expect(page).toHaveURL(/settings/, { timeout: 10_000 });

    // Back to dashboard
    await page.locator('#sidebar a:has-text("Dashboard")').click();
    await expect(page.locator('#sidebar')).toBeVisible({ timeout: 10_000 });
  });

  test('logout returns to login page', async ({ page }) => {
    const logoutBtn = page.locator('button[title="Logout"]');
    await expect(logoutBtn).toBeVisible({ timeout: 10_000 });
    await logoutBtn.click();
    await expect(page.locator('#username')).toBeVisible({ timeout: 15_000 });
  });
});
