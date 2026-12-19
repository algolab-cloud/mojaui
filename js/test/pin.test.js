// Plan 6.4, fence 1: UI SDK is pinned to one exact version, no range.
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const pkg = JSON.parse(
  readFileSync(new URL("../package.json", import.meta.url), "utf8"),
);
const exact = /^\d+\.\d+\.\d+(-[0-9A-Za-z.]+)?$/;

test("@ui-sdk/web and @ui-sdk/core share one exact version", () => {
  const web = pkg.dependencies["@ui-sdk/web"];
  const core = pkg.dependencies["@ui-sdk/core"];
  assert.match(web, exact);
  assert.equal(core, web);
});

test("the lockfile resolves @ui-sdk/core to the pinned version only", () => {
  const lock = readFileSync(
    new URL("../pnpm-lock.yaml", import.meta.url),
    "utf8",
  );
  const versions = new Set(
    [...lock.matchAll(/^  '?@ui-sdk\/core@([^:'(]+)/gm)].map((m) => m[1]),
  );
  assert.deepEqual([...versions], [pkg.dependencies["@ui-sdk/core"]]);
});
