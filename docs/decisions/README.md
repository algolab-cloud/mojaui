# Decision records

One short Markdown file per decision, named after the card that made it
(`M0-01-container-strategy.md`, `M1-02-push.md`, …). Each record says what was
decided, why, what was tried, and how to check it again.

This folder sits inside the docs app's directory but is not part of the app.

## UI SDK pin

| Package | Version | Released (npm) |
|---|---|---|
| `@ui-sdk/web` | `0.1.0-beta.25` | 10 Dec 2026 |
| `@ui-sdk/core` | `0.1.0-beta.25` | 10 Dec 2026 |

Chosen on 19 Dec 2026 as the newest release at least three days old
(plan 6.4, fence 1). `0.1.0-beta.26` was released on 18 Dec 2026, one day
earlier, and is not installed yet.

`@ui-sdk/web@0.1.0-beta.25` depends on `@ui-sdk/core@^0.1.0-beta.25`, a range
that also admits `0.1.0-beta.26`. `js/package.json` therefore sets a pnpm
override so the lockfile resolves `@ui-sdk/core` to the same exact version.
