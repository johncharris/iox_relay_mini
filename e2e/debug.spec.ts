import { test, expect } from '@playwright/test';

test('debug: check page load and console', async ({ page }) => {
  const messages: string[] = [];

  page.on('console', msg => {
    messages.push(`[${msg.type()}] ${msg.text()}`);
  });

  page.on('pageerror', err => {
    messages.push(`[PAGE_ERROR] ${err.message}`);
  });

  // Navigate and wait only for load event
  await page.goto('http://localhost:8080/', { waitUntil: 'load' });

  // Wait up to 30 seconds, checking periodically for content
  for (let i = 0; i < 30; i++) {
    await page.waitForTimeout(1_000);
    const bodyHTML = await page.locator('body').innerHTML();
    const textContent = await page.locator('body').textContent();
    if (textContent && textContent.trim().length > 0) {
      console.log(`Content appeared after ${i + 1}s`);
      console.log('Body text:', textContent.trim().substring(0, 500));
      break;
    }
    if (i === 29) {
      console.log('No visible text content after 30s');
      console.log('Body innerHTML:', bodyHTML.substring(0, 2000));
    }
  }

  // Check current URL
  console.log('Current URL:', page.url());

  // Dump console messages
  console.log('--- CONSOLE MESSAGES ---');
  for (const msg of messages) {
    console.log(msg);
  }

  // Take a screenshot
  await page.screenshot({ path: 'e2e/debug-screenshot.png' });
});
