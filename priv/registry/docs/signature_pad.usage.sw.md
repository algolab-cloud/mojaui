## Matumizi

```heex
<.field :let={c} field={@form[:signature]} label="Sahihi">
  <.signature_pad {c} typed_value={@form.params["signature_typed"]} />
</.field>
```

Onyesha tena sahihi iliyohifadhiwa kwa `signature`.

```heex
<.signature value={@contract.signature} typed={@contract.signature_typed} label="Imesainiwa na mpangaji" />
```

## Muundo

```text
signature_pad   sehemu ya kusaini
signature       sahihi iliyohifadhiwa, ya kutazama tu
```

## Thamani mbili, si moja

Fomu inatuma `signature` na `signature_typed`, na moja kati yake ni tupu. Kubali yoyote: si kila mtu anaweza kuchora. Ndani ya `field` sehemu haioni fomu, kwa hiyo ipe `typed_value`, la sivyo jina lililoandikwa linapotea ukurasa unapochorwa tena.

## Ikague kabla ya kuihifadhi

Wino unatoka kwenye kivinjari. `valid?/1` inasema kama ni path au PNG ya sehemu hii.
