## Usage

```heex
<.collapsible id="more">
  <.collapsible_trigger>Onyesha zaidi</.collapsible_trigger>
  <.collapsible_content>Sehemu iliyobaki.</.collapsible_content>
</.collapsible>
```

Kwa `on_open_change` seva inamiliki `open`; eneza `:let` kwenye kitufe.

## Composition

```text
collapsible
├─ collapsible_trigger
└─ collapsible_content
```

## Ufikikaji

Kitufe kinaripoti kama iko wazi. Andika maandishi yenye maana katika hali zote mbili.

## Collapsible au accordion

Tumia `collapsible` kwa sehemu moja na `accordion` kwa seti ya sehemu zenye vichwa.
