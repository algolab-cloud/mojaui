# Introduction

MojaUI is a set of components for Phoenix LiveView, in the look of shadcn/ui. You copy the components you want into your own app, and from then on they are your code. A small package stays behind them for the parts that must be easy to upgrade.

MojaUI is pre-alpha: you can install it from GitHub, but names may still change. The [Changelog](/docs/changelog) says what is done.

## Why copy

A design never stays the same as the library's. Somebody asks for a smaller button, a second line in the menu, another order in a dialog's footer. With a library in `deps/` you then fight its options. With a copy you open the file and change it.

- **You can read it.** A component is one Elixir file with its markup, its classes and its documentation.
- **You can change it.** No option is missing, because the source is in your app.
- **You can still update it.** The installer remembers what it wrote. It replaces a copy you never touched, and shows you the difference for one you did. See [Updating](/docs/updating).

## What is copied and what stays

| Part | Where it lives | Who changes it |
|---|---|---|
| Components and blocks | `lib/my_app_web/components/ui/` | You |
| Colours, radius, dark mode | `assets/css/moja_ui.css` | You |
| Texts of the components | `priv/gettext/<locale>/LC_MESSAGES/moja_ui.po` | You |
| The list of what is installed | `moja_ui.json` | The installer |
| Class merging, table queries, toasts, test helpers | The `moja_ui` package | Us |
| JavaScript of menus, dialogs, selects and other widgets | The `moja_ui` package | Us |

Keyboard handling and focus are easy to get wrong and tedious to repair in many copies. That is why they stay in the package, and a fix reaches you with `mix deps.update`.

## Three kinds of component

The page of a component says which kind it is, and `mix moja_ui.list` writes it as A, B or C.

- **Markup only** (A). No JavaScript is sent for it. Examples are button, card, table and data table.
- **Markup and a small script** (B). The script is a hook written inside the component file. Nothing has to be added to your `app.js`. Examples are toasts, carousel and file upload.
- **Markup and UI SDK** (C). A widget with a focus trap, arrow keys or a floating panel. Its behaviour comes from UI SDK, which ships inside the package. Examples are dialog, select, menu and date picker.

## Built for LiveView

The server owns the state. A dialog has `open`, a select has `value`, a table has a query, and all three follow your assigns. Forms use `Phoenix.HTML.Form` and its errors. Tables take streams. A widget that is open stays open while the server changes the page around it.

## How it compares

| Question | MojaUI | A component package in deps | shadcn/ui |
|---|---|---|---|
| For | Phoenix LiveView | Phoenix LiveView | React |
| The source is in your app | Yes | No | Yes |
| Changes to the look | Edit the file or the tokens | The options it offers | Edit the file or the tokens |
| Updates | One command, your edits are kept | One command | By hand or with its tool |
| Node needed | No, only for the optional chart library | Depends on the package | Yes |

A package in `deps/` is the better choice if you never want to own markup. MojaUI is for teams who will change it.

## Next

Start with the [Installation](/docs/installation). To see what there is, open the components in the menu.
