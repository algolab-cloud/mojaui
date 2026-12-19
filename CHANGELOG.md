# Changelog

## Unreleased

## 0.1.0-alpha.1 (Phase 1 gate; a tag in the private repository, not on Hex)

The core, the installer and six components taken all the way through.

- Core: `MojaUI.cn/1`, `MojaUI.Component`, `MojaUI.JS`, `MojaUI.Test`, the UI SDK
  layer (`sdk_root`, `runtime.js`, one JS build shipped in `priv/static/moja_ui`),
  the registry and `mix moja_ui.registry.build`, the theme (`moja_ui.css`), and
  `mix moja_ui.lint`.
- Installer: `mix moja_ui.init`, `add`, `list`, `diff`, `update` and `doctor`.
  `add` takes a dashed name for a snake-case one (`dropdown-menu`), and names the
  `priv/gettext/<locale>` folder to create when the components are translated
  into a locale the app does not have yet.
- Components: button; input with field and label; select; dropdown-menu; dialog;
  tooltip; and icon (Lucide), which they use. English and Kiswahili text.
- Docs app with a page per component, in English and Kiswahili, light and dark.
- Tests: core and component tests (ExUnit), the UI SDK contract (Node),
  behaviour in Chromium, WebKit and Firefox (Playwright), screenshot baselines for
  every example of the six (light and dark, 1440 and 390 px), and the fresh-install
  check (`scripts/install-check.sh`).
- The phase 0 proof apps are removed; their decision records stay in
  `docs/decisions/`.

Re-copy: none (first release).
