import { chromium } from '@playwright/test';

const BASE_URL = 'http://localhost:19090';

async function main() {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();

  // Collect console messages
  const consoleMsgs = [];
  page.on('console', msg => consoleMsgs.push(`[${msg.type()}] ${msg.text()}`));

  console.log('1. Navigating to app...');
  await page.goto(BASE_URL, { waitUntil: 'domcontentloaded', timeout: 30000 });

  // Wait for the login page to render (Jaspr client-side rendering)
  console.log('2. Waiting for login form...');
  await page.waitForSelector('#username', { timeout: 15000 });
  console.log('   ✓ Login form found');

  // Take screenshot of login page
  await page.screenshot({ path: '/tmp/pw_login_page.png', fullPage: true });
  console.log('   ✓ Screenshot saved: /tmp/pw_login_page.png');

  // Fill in credentials
  console.log('3. Filling in credentials (admin/admin)...');
  await page.fill('#username', 'admin');
  await page.fill('#password', 'admin');

  // Click sign in
  console.log('4. Clicking Sign in...');
  await page.click('button:has-text("Sign in")');

  // Wait for navigation away from login page
  console.log('5. Waiting for main page to load...');
  try {
    // Wait for either the sidebar/main content to appear, or URL to change
    await page.waitForFunction(() => {
      return !document.querySelector('#username') ||
             document.querySelector('[class*="sidebar"]') ||
             document.querySelector('nav');
    }, { timeout: 10000 });

    // Give the page a moment to fully render
    await page.waitForTimeout(2000);

    console.log('   ✓ Page transitioned after login');
  } catch (e) {
    console.log('   ✗ Timeout waiting for page transition:', e.message);
  }

  // Take screenshot of the result
  await page.screenshot({ path: '/tmp/pw_after_login.png', fullPage: true });
  console.log('   ✓ Screenshot saved: /tmp/pw_after_login.png');

  // Print current URL
  console.log(`6. Current URL: ${page.url()}`);

  // Print page title
  const title = await page.title();
  console.log(`   Page title: ${title}`);

  // Check for any visible error messages
  const errorEl = await page.$('.bg-red-50');
  if (errorEl) {
    const errorText = await errorEl.textContent();
    console.log(`   ✗ Error visible: ${errorText}`);
  } else {
    console.log('   ✓ No error messages visible');
  }

  // Print relevant console messages
  const relevantMsgs = consoleMsgs.filter(m =>
    m.includes('error') || m.includes('Error') || m.includes('401') ||
    m.includes('CORS') || m.includes('login') || m.includes('token')
  );
  if (relevantMsgs.length > 0) {
    console.log('\n   Browser console (relevant):');
    relevantMsgs.forEach(m => console.log(`     ${m}`));
  }

  await browser.close();
  console.log('\nDone.');
}

main().catch(e => { console.error(e); process.exit(1); });
