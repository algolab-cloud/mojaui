import { defineConfig, devices } from "@playwright/test";

const port = process.env.E2E_PORT ?? "4000";
// The proofs' own lab app. When set, only the proof specs run.
const externalBaseURL = process.env.E2E_BASE_URL;
// The docs app, already running elsewhere: set by scripts/e2e-docker.sh, whose
// container reaches the docs app on the host. Runs the docs specs, starts no
// server.
const docsURL = process.env.E2E_DOCS_URL;
// The examples in the fresh app of scripts/install-check.sh --all: no docs pages
// there, so what is tagged @docs and the specs of the docs app itself are left out.
const installed = !!process.env.E2E_INSTALLED;
const skipped = installed ? /@visual|@docs/ : /@visual/;

// Visual projects: Chromium only, tests tagged @visual only, and only inside
// the Playwright container (the fixtures skip them elsewhere, plan 8.6).
const visual = (theme: "light" | "dark", width: 1440 | 390) => ({
  name: `visual-${theme}-${width}`,
  grep: /@visual/,
  metadata: { theme },
  use: {
    ...devices["Desktop Chrome"],
    viewport:
      width === 1440
        ? { width: 1440, height: 900 }
        : { width: 390, height: 844 },
    colorScheme: theme,
    deviceScaleFactor: 1,
  },
});

export default defineConfig({
  // Docs specs live in tests/. Proof specs live in proofs/ and run only against
  // their own lab app, so they are picked up only when E2E_BASE_URL is set.
  testDir: ".",
  testMatch: externalBaseURL ? "proofs/**/*.spec.ts" : "tests/**/*.spec.ts",
  testIgnore: installed ? ["**/smoke.spec.ts", "**/harness.spec.ts"] : [],
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  reporter: process.env.CI ? [["list"], ["html", { open: "never" }]] : "list",
  // Baselines are made in the container only, and committed.
  snapshotPathTemplate:
    "{testDir}/__screenshots__/{projectName}/{testFilePath}/{arg}{ext}",
  expect: {
    toHaveScreenshot: {
      // Per-pixel colour distance (0..1) and the share of pixels allowed to differ.
      threshold: 0.2,
      maxDiffPixelRatio: 0.002,
      animations: "disabled",
      caret: "hide",
      scale: "css",
    },
  },
  use: {
    baseURL: externalBaseURL ?? docsURL ?? `http://localhost:${port}`,
    trace: "on-first-retry",
  },
  projects: [
    {
      name: "chromium",
      grepInvert: skipped,
      use: { ...devices["Desktop Chrome"] },
    },
    {
      name: "webkit",
      grepInvert: skipped,
      use: { ...devices["Desktop Safari"] },
    },
    {
      name: "firefox",
      grepInvert: skipped,
      use: {
        ...devices["Desktop Firefox"],
        launchOptions: {
          // Leaving a page cuts Phoenix's live-reload socket while it connects.
          // Firefox counts that as a failure of the host and makes every later
          // socket wait longer, the LiveView one too, until a page does not
          // connect in time.
          firefoxUserPrefs: { "network.websocket.delay-failed-reconnects": false },
        },
      },
    },
    visual("light", 1440),
    visual("dark", 1440),
    visual("light", 390),
    visual("dark", 390),
  ],
  // The proofs set E2E_BASE_URL to their own lab app and start it themselves.
  // MIX_BUILD_ROOT and the rest of the environment pass through to the server.
  webServer:
    externalBaseURL || docsURL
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
