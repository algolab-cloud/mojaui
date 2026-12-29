# Commands

mojaui has seven Mix tasks. Run them from the root of your app, or from the web app of an umbrella. `mix help moja_ui.add` prints the full text of one.

| Task | What it does |
|---|---|
| `mix moja_ui.init` | Sets mojaui up, once |
| `mix moja_ui.add` | Copies components and blocks into your app |
| `mix moja_ui.list` | Shows what there is and what you have |
| `mix moja_ui.diff` | Compares your copies with the registry |
| `mix moja_ui.update` | Brings your copies up to date, keeping your edits |
| `mix moja_ui.doctor` | Checks that everything fits together |
| `mix moja_ui.lint` | Checks component files against the design rules |

## init

```sh
mix moja_ui.init
```

Writes the theme, the import files and `moja_ui.json`, and installs `icon`. The [Installation](/docs/installation) lists every file.

| Option | Meaning |
|---|---|
| `--namespace` | The module prefix of the components. Default: `MyAppWeb.Components.UI` |
| `--path` | The folder of the components. Default: `lib/my_app_web/components/ui` |
| `--no-gettext` | English texts only, for an app without Gettext |
| `--yes` | Do not ask before writing |
| `--dry-run` | Print every write, write nothing |

Choose the namespace and the path on the first run. They are kept in `moja_ui.json`, and a different value later is refused.

## add

```sh
mix moja_ui.add select dialog
mix moja_ui.add sign-in-simple
mix moja_ui.add --all
```

Names are those of `mix moja_ui.list`. A dash may stand for the underscore. For each component, and first for the ones it needs, `add`:

- copies the file and puts it in your namespace
- imports it in `ui.ex`, and its widget in `assets/js/moja_ui.js`
- adds its texts to your `.po` files
- notes the copy in `moja_ui.json`
- prints the size of the JavaScript it brings

| Option | Meaning |
|---|---|
| `--all` | Every component and block |
| `--force` | Overwrite copies you edited, and files `add` did not write |
| `--yes` | Do not ask before installing what a component needs |
| `--dry-run` | Print every write, write nothing |
| `--namespace`, `--path` | As for `init`, when you run `add` first |
| `--registry` | Read another registry folder. See [The registry](/docs/registry) |

Without `--force` your edits are safe. `add` stops, names the file and writes nothing at all:

```text
lib/my_app_web/components/ui/button.ex: edited since it was installed (its hash differs from moja_ui.json)
** (Mix) moja_ui.add: nothing was written. Use --force to overwrite, or mix moja_ui.diff to see the changes.
```

## list

```sh
mix moja_ui.list
```

One row for each component: its class, the gzipped size of its JavaScript, the version you installed, and `edited` or `missing` where that is so. Blocks come after the components.

## diff

```sh
mix moja_ui.diff
mix moja_ui.diff select
```

For every installed component, or the ones you name, it says one of these and shows the lines that differ:

| It says | It means |
|---|---|
| `up to date` | Your copy is the registry's |
| `registry changed` | There is a newer version, and you did not edit yours |
| `edited here` | You changed your copy |
| `registry changed and edited here` | Both |
| `missing here` | The file is gone |
| `not in this registry` | It came from another registry |

With `--exit-code` it ends with status 1 when anything is not up to date. Note that your own edits count too.

## update

```sh
mix moja_ui.update
mix moja_ui.update select --dry-run
```

Replaces the copies you never edited. Beside an edited one it writes the new version as `select.ex.new` and leaves yours alone. [Updating](/docs/updating) walks through it.

| Option | Meaning |
|---|---|
| `--dry-run` | Print every write, write nothing |

## doctor

```sh
mix moja_ui.doctor
```

Checks that the recorded files exist, that the copies fit the version of the package, that each widget is imported, that no colour of the theme was renamed, and that every locale has the texts. Errors give exit status 1, warnings do not, so it is good in CI. It writes nothing.

## lint

```sh
mix moja_ui.lint
mix moja_ui.lint lib/my_app_web/components
```

Reads your component files as text and reports what breaks the design rules: a fixed colour such as `bg-red-500` in place of a token, a radius outside the scale, a focus ring that is too faint, or text that is not translated. Without a path it reads the folder of your components.

| Option | Meaning |
|---|---|
| `--format json` | One JSON array of findings and nothing else, for tools |
| `--registry` | Read a registry's `components` and `examples` folders, for people who write one |

The rules are those of the library. If your app is in one language only, the `bare-text` rule will complain about your own texts, and you can leave it.
