Kitelezi kinachochagua namba moja kutoka kwenye kiwango, au namba mbili na zaidi.

Kikiwa na namba moja ni HTML tu, hakuna JavaScript. Kinatoa `<input type="range">` asilia, kwa hiyo vitufe vya mshale, `Home`, `End` na `PageUp`/`PageDown` vinakisogeza, mguso unakiburuza, fomu inakituma, na kisoma-skrini kinatangaza thamani yake bila msaada wowote. Njia na kitovu vinachorwa kwa pseudo-elements za vitelezi za kivinjari.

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

## Vishikio viwili au zaidi

Toa orodha, na kila namba ndani yake hupata kishikio chake:

```heex
<.slider id="price" name="price" value={[20, 80]} min_distance={5} aria-label="Bei" />
```

Kila kishikio pia ni input asilia ya range, kwa hiyo vitufe, fomu na kisoma-skrini hufanya kazi vilevile. Fomu hupata orodha: jina hutumwa kama `price[]`, thamani moja kwa kila kishikio, ndogo kwanza. Ukitumia `field`, uga wa fomu uwe na orodha. Kishikio husimama kwa jirani yake, au `min_distance` kabla yake.

Hook ndogo iliyowekwa pamoja (`phx-hook=".Slider"`) husogeza vishikio na sehemu iliyojazwa ndani ya kivinjari, na kubonyeza njia huchukua kishikio kilicho karibu zaidi. Kwa hiyo vitelezi hivi vinahitaji `id`. `id` ni ya input ya kwanza, kwa ajili ya lebo; zinazofuata ni `<id>-2`, `<id>-3`, na kisanduku kinachozizunguka ni `<id>-slider`.

`aria-label` hulipa kundi jina, na kila kishikio kina jina ndani yake: "Thamani ndogo zaidi" na "Thamani kubwa zaidi" vikiwa viwili. `labels` hutoa majina yako mwenyewe.

## Wima

`orientation="vertical"` husimamisha kitelezi, thamani ndogo zaidi ikiwa chini. Hujaza urefu wa kisanduku chake na huwa na angalau 11rem; `class` huweka urefu mwingine (`h-60 min-h-0`).

## Ukubwa, rangi, alama na thamani

`size` ni `sm`, `default` au `lg`, na `tone` ni rangi ya sehemu iliyojazwa. `marks` inachora mstari mdogo kwenye kila namba unayotoa, na maandishi chini yake ukitoa `{namba, maandishi}`; alama hazishiki kishikio, `step` ndiyo inayofanya hivyo. `bubble` inaonyesha namba kwenye kishikio: `active` kishikio kikiwa na kitovu, `always` wakati wote, na `suffix` baada yake (`"%"`), ambayo kisoma-skrini pia kinaisoma.

Ukiweka mojawapo ya hizi kitelezi kinachorwa kama chenye vishikio kadhaa, na hook, kwa hiyo kinahitaji `id`.

## Sehemu iliyojazwa

Hii inahusu kitelezi cha mlalo chenye kishikio kimoja; vingine hurekebisha sehemu iliyojazwa vyenyewe.

Firefox inachora sehemu iliyojazwa ya njia yenyewe, na inaiweka chini ya kitovu kinaposogea. Chrome na Safari hazina pseudo-element kama hiyo, kwa hiyo sehemu iliyojazwa inafuata thamani ambayo seva ilichora mwisho. Kwenye fomu ya LiveView yenye `phx-change` hiyo ni kila mwendo wa kitovu, kwa hiyo vyote viwili vinakubaliana daima; kwenye fomu ya kawaida isiyo na `phx-change`, sehemu iliyojazwa inabaki mahali thamani ilipoanzia hadi ukurasa uchorwe tena. Ili kuonyesha namba kando ya kitelezi, ichore kutoka tukio lile lile la `phx-change`: kivinjari hakina cha kuonyesha namba nacho.

Kitelezi kinahitaji jina: `<.label for={id}>`, `<.field>`, au `aria-label` kwenye sifa.

## Sifa

- `id`: id ya kitelezi. Inahitajika kwa vishikio kadhaa na kwa wima. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: namba ya sasa, au orodha ya namba, kishikio kimoja kwa kila moja. Bila hiyo kitovu kinaanzia katikati, kama cha kivinjari. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:volume]`. Unatoa id, jina, thamani na `aria-invalid`.
- `min`: thamani ya chini (kawaida 0).
- `max`: thamani ya juu (kawaida 100).
- `step`: hatua ya kila mwendo (kawaida 1).
- `orientation`: `horizontal` (kawaida) au `vertical`.
- `min_distance`: umbali mdogo zaidi kati ya vishikio viwili jirani (kawaida 0). Tumia kizidishio cha `step`.
- `labels`: majina ya vishikio, kidogo kwanza.
- `size`: kishikio cha px 12 (`sm`), px 16 (`default`) au px 24 (`lg`), na njia inayolingana.
- `tone`: rangi ya sehemu iliyojazwa: `primary`, `neutral`, `success` au `destructive`.
- `marks`: namba za kuwekewa alama kwenye njia, au `{namba, maandishi}`.
- `bubble`: inaonyesha namba kwenye kishikio: `none`, `active` (kikiwa na kitovu) au `always`.
- `suffix`: inaandikwa baada ya namba, kama `%`.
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
| `Tab` | Huenda kwenye kishikio kinachofuata, vikiwa kadhaa |
