# Updating

There are two things to update: the package, and your copies. They move apart on purpose. The package can be new while a component stays as you like it.

## 1. Update the package

```sh
mix deps.update moja_ui
```

With a path dependency, update the checkout instead. The widgets, `MojaUI.TableQuery`, toasts and the test helpers are now new. Your components are still the old ones, and that is fine. If one no longer fits the package, compiling warns you and names the command to run.

## 2. See what changed

```sh
mix moja_ui.diff
```

```text
* button: up to date
* card: registry changed
    --- a/lib/my_app_web/components/ui/card.ex (your copy)
    +++ b/lib/my_app_web/components/ui/card.ex (registry, rewritten)
    ...
* select: registry changed and edited here

1 up to date, 1 registry changed, 1 registry changed and edited here
```

The lines with `-` are yours, those with `+` are the registry's, already with your module names. The [Changelog](/docs/changelog) says why, and lists under "Re-copy" what is worth taking.

## 3. Take it

```sh
mix moja_ui.update
```

What happens depends on one question: did you edit the file?

| Your copy | What `update` does |
|---|---|
| Not edited | Replaces it, with its new texts and widgets |
| Edited, and the registry changed | Leaves it alone, writes the new one beside it as `select.ex.new`, and prints the difference |
| Edited, and the registry did not change | Nothing |
| Gone | Nothing. `mix moja_ui.add` brings it back |

Nothing is merged for you. A wrong merge in markup is hard to see, and you know best why you changed it.

Afterwards:

```sh
mix moja_ui.doctor
mix test
```

## Take over a .new file

Open both files side by side. Bring what you want into yours, and delete the `.new` file. It is not compiled, so it does no harm while you decide.

If you would rather have the new version and do your change again:

```sh
mv lib/my_app_web/components/ui/select.ex.new lib/my_app_web/components/ui/select.ex
```

Then run `mix moja_ui.add select`. The file is already the registry's, so nothing is written over; only the note in `moja_ui.json` is put right. `mix moja_ui.add select --force` does both steps in one go.

## The theme

`assets/css/moja_ui.css` is yours and is never updated. When a new version has a new colour, `mix moja_ui.doctor` names the variable that is missing. Copy it from `deps/moja_ui/priv/registry/theme/moja_ui.css`.

## Keep updates easy

- **Commit before you update.** Then `git diff` shows exactly what came in.
- **Change as little as you can in the copy.** A different colour belongs in the theme, a wider button in `class`. Edit the file when the markup must change.
- **Wrap rather than edit** when you need something on top. A `price_button` in your own module, drawn with `<.button>`, never conflicts.
- **Commit `moja_ui.json`.** It is how the installer knows what you edited.
