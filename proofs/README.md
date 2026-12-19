# Proofs

Each proof answers one open technical question with running code before
anything is built on it (plan, Phase 0).

- Each proof is its own throw-away Phoenix app in `proofs/<name>/`, generated
  with `mix phx.new <name> --no-ecto --no-mailer --no-dashboard`.
- A proof uses the UI SDK packages installed in `../../js/node_modules`, found
  through esbuild's `NODE_PATH` (add `Path.expand("../../../js/node_modules", __DIR__)`
  from the proof's `config/`).
- Proofs are never part of the Hex package (`mix.exs` `package/0` does not list
  `proofs/`).
- Each proof ends with a decision record in `docs/decisions/`. The proof app is
  deleted at the Phase 1 gate (M1-19), once its record is written.
- Browser checks run with the Playwright setup in `e2e/`, with `E2E_BASE_URL`
  pointing at the proof app.

| Card | Proof | Port |
|---|---|---|
| M0-01 | Container strategy (`:attrs`) | 4101 |
| M0-02 | JavaScript shipped through `deps/` | 4102 |
| M0-03 | Server-searched combobox | 4103 |
