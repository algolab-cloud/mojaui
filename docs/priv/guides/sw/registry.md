# Rejista

Rejista ni orodha inayosomwa na `mix moja_ui.add`: folda yenye vijenzi, maandishi yake, na `registry.json` moja inayovieleza. Unaweza kutengeneza yako, ili kushiriki vijenzi kati ya programu za kampuni yako.

## Umbo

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

## Kijenzi

Kiandike kama function component yoyote, kwa majina mawili ya muda ambayo ni tofauti katika kila programu. `MojaUI.Components` inakuwa namespace ya programu, na `MojaUI.Host.Gettext` backend yake ya Gettext.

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

`use MojaUI.Component` inaleta `Phoenix.Component`, visaidizi vya madarasa `cn/1` na `variants/2`, na `JS`.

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

| Uga | Maana |
|---|---|
| `name` | Watu wanachoandika baada ya `add`. Herufi ndogo na mistari ya chini |
| `class` | `a` kwa HTML tu, `b` yenye hook, `c` yenye wijeti |
| `description` | Sentensi moja |
| `files` | Faili za msimbo, kuanzia folda ya `registry.json` |
| `depends_on` | Majina ndani ya rejista hiyohiyo ambayo lazima yawepo pia |
| `js` | Wijeti za kuleta, kama `dialog`. Kwa aina `c` tu |
| `gettext` | Maandishi ya kunakili kwenye faili za `.po` za programu |
| `block` | `true` kwa sehemu tayari. Hapo inaorodheshwa peke yake |
| `group` | `"ai"` huweka kijenzi kwenye kundi la AI |
| `docs_only` | `true` kwa kipengee ambacho ni maelezo tu na hakiwezi kuongezwa |

Vipengee vya maktaba yenyewe vina uga zaidi, kama `js_gz_kb`, `examples` na `since`. Ni kwa ajili ya tovuti hii na `list`, na unaweza kuviacha.

## Maandishi

Faili ni faili za kawaida za Gettext. `moja_ui.pot` ina kila maandishi mara moja, na kila lugha tafsiri yake:

```po
msgid ""
msgstr ""
"Language: sw\n"

msgid "Price"
msgstr "Bei"
```

## Itumie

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

`list`, `diff` na `update` zinapokea `--registry` kwa njia hiyohiyo:

```sh
mix moja_ui.list --registry ../kit
mix moja_ui.update price_tag --registry ../kit
```

Folda inaweza kuwa nakala ya Git, submodule au kitegemezi kama `deps/our_kit/priv/registry`. Inasomwa kutoka kwenye diski. Bado hakuna upakuaji kutoka kwenye anwani.

## Rejista mbili katika programu moja

- Bila `--registry`, amri zinasoma ya maktaba. Vijenzi vyako hapo vinaonekana kama `not in this registry` na vinaachwa kama vilivyo.
- `depends_on` inaangalia rejista moja tu. Kama `price_tag` inachorwa kwa `button` ya maktaba, iache nje ya orodha, ongeza `button` kwanza, na useme hivyo ndani ya maelezo yako.
- Majina yanashirikiwa. Kijenzi chako kinachoitwa `button` kingezuia kile cha maktaba, kwa hiyo chagua mengine.

## Angalia ya maktaba

Rejista iliyo nyuma ya tovuti hii inaweza kusomwa kama JSON kwenye `/r/registry.json`, na ndani ya programu yako kwenye `deps/moja_ui/priv/registry/`.
