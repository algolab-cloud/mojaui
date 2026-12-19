import { defineConfig, devices } from "@playwright/test";

const port = process.env.E2E_PORT ?? "4000";
const externalBaseURL = process.env.E2E_BASE_URL;

export default defineConfig({
  // Docs specs live in tests/. Proof specs live in proofs/ and run only against
  // their own lab app, so they are picked up only when E2E_BASE_URL is set.
  testDir: ".",
  testMatch: externalBaseURL ? "proofs/**/*.spec.ts" : "tests/**/*.spec.ts",
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  reporter: process.env.CI ? [["list"], ["html", { open: "never" }]] : "list",
  use: {
    baseURL: externalBaseURL ?? `http://localhost:${port}`,
    trace: "on-first-retry",
  },
  projects: [
    { name: "chromium", use: { ...devices["Desktop Chrome"] } },
    { name: "webkit", use: { ...devices["Desktop Safari"] } },
    { name: "firefox", use: { ...devices["Desktop Firefox"] } },
  ],
  // The proofs set E2E_BASE_URL to their own lab app and start it themselves.
  webServer: externalBaseURL
    ? undefined
    : {
        command: "mix phx.server",
        cwd: "../docs",
        env: { PORT: port, MIX_ENV: "dev" },
        url: `http://localhost:${port}`,
        reuseExistingServer: true,
        timeout: 180_000,
      },
});
