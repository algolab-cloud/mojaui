// The shared e2e/playwright.config.ts has testDir "./tests", so a spec in
// e2e/proofs/ is never found by `npx playwright test proofs/combobox.spec.ts`.
// This config reuses it (projects, baseURL from E2E_BASE_URL) and points at
// e2e/proofs/combobox.spec.ts. Run from e2e/:
//   E2E_BASE_URL=http://localhost:4103 npx playwright test -c ../proofs/combobox/playwright.config.ts
import base from "../../e2e/playwright.config";

export default {
  ...base,
  testDir: "../../e2e/proofs",
  testMatch: "combobox.spec.ts",
  outputDir: "../../e2e/test-results/proof-combobox",
};
