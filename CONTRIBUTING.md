# Contributing to mojaui

Thank you for helping. This file is for people; coding agents also read
`AGENTS.md`. The rules for components are in `CONVENTIONS.md`, and a pull request
that breaks one is sent back with a pointer to the rule.

## Before you start

- For a new component or a change to an existing component's API, open an issue
  first (the "Component" template), so we agree on the shape before you write it.
- For a bug, open an issue with a way to see it (the "Bug" template).
- Small fixes (a typo, a Kiswahili wording, a missing `aria-` attribute) can go
  straight to a pull request.

## Set-up

You need the versions in `.tool-versions` (Elixir, Erlang, Node.js and pnpm). Node
is needed only to work on mojaui itself; an app that uses mojaui never needs it.

```sh
mix deps.get                              # the core package
cd docs && mix setup && cd ..             # the docs app
cd js && pnpm install --frozen-lockfile && cd ..   # UI SDK and the build
cd e2e && npm ci && npx playwright install && cd .. # browser tests
```

Run the docs app with `cd docs && mix phx.server` and open
`http://localhost:4000`.

## Checks

```sh
mix check                                 # format, compile with warnings as errors, test
cd docs && mix precommit                  # docs app and component render tests
cd js && pnpm test                        # contract, runtime and build tests
cd e2e && npx playwright test             # behaviour tests in Chromium, WebKit and Firefox
```

Run the browser tests in all three engines. A pass in Chromium alone is not a pass.
Generated files (`priv/registry/registry.json`, the merged `.po` files,
`js/src/sdk-contract.json`, `priv/static/moja_ui/`) are built, never edited by
hand; rebuild them with `mix moja_ui.registry.build` and `cd js && pnpm build`.

## What a component pull request contains

The same list as `CONVENTIONS.md`, "Pull request checklist":

- the component, `priv/registry/components/<name>.ex`, with a moduledoc that names
  the WAI-ARIA Authoring Practices pattern and has a `## Keyboard` section;
- its JSON part, `priv/registry/components/<name>.json`;
- the English and Kiswahili text parts, `<name>.en.po` and `<name>.sw.po`, with
  every visible or announced string in `dgettext("moja_ui", …)`;
- at least one example in `priv/registry/examples/<name>/`, with its own text parts;
- the render test, `docs/test/components/<name>_test.exs`, asserting ids, classes,
  attributes, events, and one English and one Kiswahili text;
- for classes B and C, the Playwright test `e2e/tests/<name>.spec.ts`, and for
  class C the contract part `js/src/contract/<widget>.json`;
- the generated files rebuilt.

A test you add should be shown to fail once: break the code briefly, watch the test
fail, and put the code back.

## Look and language

Components match the shadcn/ui new-york v4 docs page of the same name, side by side,
in both themes, when the theme has the style "Standard". The default style, "Calm", has
fainter lines, less shadow and softer corners. The one deliberate difference is the focus ring (`CONVENTIONS.md`,
"Focus"). Text ships in English and Kiswahili; please write plain, everyday
Kiswahili, and say in the pull request if you are unsure of a phrase so someone
can check it.

## Licence

mojaui is released under the MIT licence (`LICENSE`). By contributing, you agree
that your contribution is licensed under the same terms. Do not copy code into
mojaui from a source whose licence does not allow it, and do not add a dependency
without saying so in the pull request.

## Response time

mojaui is maintained in spare time. There is no promise of a response time before
version 1.0: an issue or pull request may wait. Opening one is still welcome.
