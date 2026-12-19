## What and why

<!-- One or two sentences. Link the issue if there is one. -->

## Checklist

For a component pull request (see `CONVENTIONS.md`, "Pull request checklist"):

- [ ] Component `priv/registry/components/<name>.ex`, with a moduledoc: one sentence, class, APG pattern, `## Keyboard` section
- [ ] JSON part `priv/registry/components/<name>.json`
- [ ] Text parts `<name>.en.po` and `<name>.sw.po`; every visible or announced string in `dgettext("moja_ui", …)`
- [ ] At least one example in `priv/registry/examples/<name>/`, with its own `en` and `sw` parts
- [ ] Render test `docs/test/components/<name>_test.exs`: ids, classes, attributes, events, one English and one Kiswahili text; seen to fail once
- [ ] Classes B and C: Playwright test `e2e/tests/<name>.spec.ts`, passing in Chromium, WebKit and Firefox, with `axeCheck` in both themes
- [ ] Class C: contract part `js/src/contract/<widget>.json`
- [ ] Compared with the shadcn/ui new-york v4 page in light and dark, at 1440, 900 and 390 px (only the focus ring differs)
- [ ] Generated files rebuilt, not hand-edited
- [ ] `mix check`, `cd docs && mix precommit` and `mix moja_ui.lint --registry` pass
- [ ] No new dependency, hex colour, palette colour, bare `rounded`, `ring-ring/50`, physical direction utility, English attribute default or untranslated text

For anything else, tick what applies and delete the rest.

## Contribution licence

- [ ] I agree that my contribution is licensed under the MIT licence of this repository
