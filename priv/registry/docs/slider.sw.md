Kitelezi kinachochagua namba moja kutoka kwenye kiwango.

Daraja A: HTML tu, hakuna JavaScript. Kinatoa `<input type="range">` asilia, kwa hiyo vitufe vya mshale, `Home`, `End` na `PageUp`/`PageDown` vinakisogeza, mguso unakiburuza, fomu inakituma, na kisoma-skrini kinatangaza thamani yake bila msaada wowote. Njia na kitovu vinachorwa kwa pseudo-elements za vitelezi za kivinjari.

Umbo ni la shadcn: njia ya `h-1.5` yenye pembe za duara kwa `bg-muted`, sehemu iliyojazwa ya `bg-primary` hadi kitovuni, na kitovu cha duara cha `size-4` chenye mpaka wa `border-primary`.

```heex
<.slider id="volume" name="volume" value={40} min={0} max={100} step={5} aria-label="Sauti" />
```

Ukiweka `field={@form[:volume]}`, id, jina na thamani vinatoka kwenye uga wa fomu. Ndani ya `<.field>` lebo, maelezo na maandishi ya kosa vinaunganishwa kwa ajili yako:

```heex
<.field :let={c} field={@form[:volume]} label="Sauti">
  <.slider {c} min={0} max={100} />
</.field>
```

## Kisichofanya

Input ya range asilia ina kitovu kimoja, kwa hiyo hakuna kitelezi chenye vitovu viwili, na ni cha mlalo tu. Chagua kiwango kwa vitelezi viwili (cha chini na cha juu).

## Sehemu iliyojazwa

Firefox inachora sehemu iliyojazwa ya njia yenyewe, na inaiweka chini ya kitovu kinaposogea. Chrome na Safari hazina pseudo-element kama hiyo, kwa hiyo sehemu iliyojazwa inafuata thamani ambayo seva ilichora mwisho. Kwenye fomu ya LiveView yenye `phx-change` hiyo ni kila mwendo wa kitovu, kwa hiyo vyote viwili vinakubaliana daima; kwenye fomu ya kawaida isiyo na `phx-change`, sehemu iliyojazwa inabaki mahali thamani ilipoanzia hadi ukurasa uchorwe tena. Ili kuonyesha namba kando ya kitelezi, ichore kutoka tukio lile lile la `phx-change`: kivinjari hakina cha kuonyesha namba nacho.

Kitelezi kinahitaji jina: `<.label for={id}>`, `<.field>`, au `aria-label` kwenye sifa.

## Sifa

- `id`: id ya kitelezi. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: namba ya sasa. Bila hiyo kitovu kinaanzia katikati, kama cha kivinjari. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:volume]`. Unatoa id, jina, thamani na `aria-invalid`.
- `min`: thamani ya chini (kawaida 0).
- `max`: thamani ya juu (kawaida 100).
- `step`: hatua ya kila mwendo (kawaida 1).
- `disabled`: inazima kitelezi.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwa hiyo yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `aria-label`, `aria-valuetext`, `aria-*` nyingine, `phx-*`.

## Kibodi

Mtindo: Slider

| Kitufe | Kitendo |
| --- | --- |
| `ArrowRight`, `ArrowUp` | Huongeza thamani kwa `step` moja |
| `ArrowLeft`, `ArrowDown` | Hupunguza thamani kwa `step` moja |
| `Home` | Huweka thamani ya chini |
| `End` | Huweka thamani ya juu |
| `PageUp`, `PageDown` | Huongeza au kupunguza thamani kwa hatua kubwa zaidi |
