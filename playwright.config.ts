import { defineConfig, devices } from '@playwright/test';

// Runs against the production build: `npm run build && npm test`.
export default defineConfig({
  testDir: 'tests',
  use: { baseURL: 'http://127.0.0.1:4322', trace: 'off' },
  webServer: {
    command: 'npx astro preview --port 4322 --host 127.0.0.1 --ignore-lock',
    url: 'http://127.0.0.1:4322',
    reuseExistingServer: true,
  },
  projects: [
    { name: 'desktop', use: { ...devices['Desktop Chrome'] } },
    { name: 'mobile', use: { ...devices['Pixel 7'] } },
  ],
});
