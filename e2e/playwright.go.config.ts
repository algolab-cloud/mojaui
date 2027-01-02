// The browser tests of the Go edition (../go), against its demo server:
//
//   npx playwright test -c playwright.go.config.ts
//   npx playwright test -c playwright.go.config.ts tests/dialog --project chromium
//   E2E_PORT=4150 bash scripts/e2e-docker.sh -c playwright.go.config.ts   # with ./demo.sh running
//
// They are the specs of the docs app, unchanged, of every component that go/ui
// has, and the ones in go/ for htmx. A test that has no meaning without
// LiveView is named, with the reason, in go/skips/<component>.json:
//
//   [{ "title": "the title, or a part of it", "why": "..." }]
//
// A test that calls `reconnect` skips itself: there is no socket to lose.
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import base from "./playwright.config";
import { defineConfig } from "@playwright/test";

process.env.E2E_HTMX = "1";
const port = process.env.E2E_PORT ?? "4150";
// Both are set in the container of scripts/e2e-docker.sh.
const running = process.env.E2E_DOCS_URL;
const root = process.env.E2E_REPO_ROOT ?? join(__dirname, "..");

const names = (folder: string, ending: string) =>
  readdirSync(join(root, folder))
    .filter((file) => file.endsWith(ending))
    .map((file) => file.slice(0, file.length - ending.length));

const components = names("priv/registry/examples", "");
const ported = new Set([...names("go/ui", ".templ"), ...names("go/cmd/demo/examples", ".templ")]);

// input_group.spec.ts is input_group's, and calendar_months.spec.ts calendar's.
const owner = (spec: string) =>
  components
    .filter((name) => spec === name || spec.startsWith(`${name}_`))
    .sort((a, b) => b.length - a.length)[0];
// These look at many components at once. The others are about pages of the docs site.
const shared = [
  ...["ai", "before_script", "every_example", "hover", "labels", "pending_press"],
  ...["placement", "refused_press", "same_look"],
];
const specs = names("e2e/tests", ".spec.ts").filter(
  (spec) => shared.includes(spec) || ported.has(owner(spec)),
);

const escape = (text: string) => text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
const left = specs.flatMap((spec) => {
  const file = join(__dirname, "go/skips", `${owner(spec)}.json`);
  if (!existsSync(file)) return [];
  return JSON.parse(readFileSync(file, "utf8")).map(
    ({ title }: { title: string }) => new RegExp(`${escape(spec)}\\.spec\\.ts .*${escape(title)}`),
  );
});

export default defineConfig({
  ...base,
  testMatch: [...specs.map((spec) => `tests/${spec}.spec.ts`), "go/*.spec.ts"],
  grepInvert: [/@visual|@docs/, ...left],
  use: { ...base.use, baseURL: running ?? `http://localhost:${port}` },
  projects: base
    .projects!.filter((p) => !p.name!.startsWith("visual-"))
    .map(({ grepInvert: _, ...project }) => project),
  webServer: running
    ? undefined
    : {
        command: `./demo.sh -addr localhost:${port}`,
        cwd: "../go",
        url: `http://localhost:${port}`,
        reuseExistingServer: true,
        timeout: 120_000,
      },
});
