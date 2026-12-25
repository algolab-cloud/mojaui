# The registry

The registry is the list that `mix moja_ui.add` reads: a folder with the components, their texts, and one `registry.json` that describes them. You can make one of your own, to share components between the apps of your company.

## The shape

```text
kit/
  registry.json
  components/
    price_tag.ex
  gettext/
    moja_ui.pot
    en/LC_MESSAGES/moja_ui.po
    sw/LC_MESSAGES/moja_ui.po
```

## A component

Write it like any function component, with two placeholders for names that differ in each app. `MojaUI.Components` becomes the namespace of the app, and `MojaUI.Host.Gettext` its Gettext backend.

```elixir
# components/price_tag.ex
defmodule MojaUI.Components.PriceTag do
  @moduledoc "An amount with its currency."
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  attr :amount, :integer, required: true
  attr :currency, :string, default: "TZS"
  attr :class, :any, default: nil
  attr :rest, :global

  def price_tag(assigns) do
    ~H"""
    <span class={cn(["inline-flex items-baseline gap-1 font-medium tabular-nums", @class])} {@rest}>
      <span class="sr-only">{dgettext("moja_ui", "Price")}:</span>
      <span class="text-xs text-muted-foreground">{@currency}</span>
      {@amount}
    </span>
    """
  end
end
```

`use MojaUI.Component` brings `Phoenix.Component`, the class helpers `cn/1` and `variants/2`, and `JS`.

## registry.json

```json
{
  "components": [
    {
      "name": "price_tag",
      "class": "a",
      "description": "An amount with its currency.",
      "files": ["components/price_tag.ex"],
      "depends_on": [],
      "js": [],
      "gettext": ["Price"]
    }
  ]
}
```

| Field | Meaning |
|---|---|
| `name` | What people type after `add`. Lower case with underscores |
| `class` | `a` for markup only, `b` with a hook, `c` with a widget |
| `description` | One sentence |
| `files` | The source files, from the folder of `registry.json` |
| `depends_on` | Names in the same registry that must be there too |
| `js` | Widgets to import, such as `dialog`. Only for class `c` |
| `gettext` | The texts to copy into the app's `.po` files |
| `block` | `true` for a block. It is then listed apart |
| `group` | `"ai"` puts the entry in the group AI |
| `docs_only` | `true` for an entry that is only documentation and cannot be added |

The library's own entries have more fields, such as `js_gz_kb`, `examples` and `since`. They are for this site and for `list`, and you can leave them out.

## The texts

The files are ordinary Gettext files. `moja_ui.pot` has every text once, and each language its translation:

```po
msgid ""
msgstr ""
"Language: sw\n"

msgid "Price"
msgstr "Bei"
```

## Use it

```sh
mix moja_ui.add price_tag --registry ../kit
```

```text
* creating lib/my_app_web/components/ui/price_tag.ex
* updating lib/my_app_web/components/ui/ui.ex
* updating priv/gettext/moja_ui.pot
* updating priv/gettext/en/LC_MESSAGES/moja_ui.po
* updating priv/gettext/sw/LC_MESSAGES/moja_ui.po
* updating moja_ui.json
```

`list`, `diff` and `update` take `--registry` in the same way:

```sh
mix moja_ui.list --registry ../kit
mix moja_ui.update price_tag --registry ../kit
```

The folder can be a Git checkout, a submodule or a dependency such as `deps/our_kit/priv/registry`. It is read from disk. There is no download from an address yet.

## Two registries in one app

- Without `--registry`, the commands read the library's own. Your components then show as `not in this registry` and are left as they are.
- `depends_on` looks in one registry only. If `price_tag` is drawn with the library's `button`, leave it out of the list, add `button` first, and say so in your description.
- Names are shared. A component of yours called `button` would stand in the way of the library's, so choose others.

## Look at the library's

The registry behind this site can be read as JSON at `/r/registry.json`, and in your app at `deps/moja_ui/priv/registry/`.
