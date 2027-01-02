Picha ambayo mtu anaikata kabla haijapakiwa. Fremu inabaki katikati, na picha inasogezwa, inakuzwa, inanyooshwa, inazungushwa na kugeuzwa nyuma yake.

```heex
<form id="profile" phx-change="validate" phx-submit="save">
  <.image_cropper id="photo" label="Picha yako" upload={@uploads.photo} aspect="1:1"
    shape="circle" width={512} />
</form>
```

Kivinjari kinakata picha, na sehemu hiyo tu inapakiwa kwa `allow_upload` ya LiveView yako. Upakiaji unachukua faili moja, na fomu yake inahitaji `phx-change`:

```elixir
allow_upload(socket, :photo, accept: ~w(.jpg .jpeg .png), max_entries: 1, auto_upload: true)
```

## Kinachopakiwa

`format` ni `jpeg`, `png` (inatunza sehemu zinazopitisha mwanga) au `webp`; kivinjari kisichoweza kuandika WebP kinatuma JPEG, kwa hiyo kubali zote mbili. `width` ni upana mkubwa kabisa wa matokeo, kwa pikseli. Picha ndogo haikuzwi. `min_width` na `min_height` zinasema ni kiasi gani cha picha lazima kibaki, na picha iliyo ndogo zaidi inakataliwa.

Kwa `shape="circle"` fremu ni ya duara, na matokeo ni mraba unaoizunguka.

## Namba tu

Kutunza picha yote na kuikata kwenye seva, au inapoonyeshwa tu, acha `upload` na toa `src` pamoja na `field` (au `name` na `value`). Thamani ni maandishi mafupi ya JSON, ambayo `read/1` inayakagua na kuyasoma:

```elixir
{:ok, crop} = MojaUI.Components.ImageCropper.read(params["crop"])
#=> %{x: 120, y: 80, width: 1600, height: 900, rotate: 0.0, flip: false,
#     source_width: 2400, source_height: 1600}
```

Zote ni pikseli za picha. Fanya kwa mpangilio huu: igeuze kushoto kwenda kulia, izungushe kwa digrii za `rotate` kwa mwelekeo wa saa (eneo lake linakua), kisha kata `width` kwa `height` kwenye `x` na `y`. `cropped_image/1` inaonyesha picha iliyokatwa hivyo, bila kutengeneza faili.

Ukiwa na `upload` na `name` vyote vinatumwa.

## Sifa

- `id`: kitambulisho. Kinahitajika bila `field`.
- `label`: picha ni ya nini, kama "Picha yako". Jina kwa kisoma skrini.
- `upload`: upakiaji kutoka `allow_upload`, wenye `max_entries: 1`. Bila hiyo namba tu zinatumwa.
- `src`: picha ya kuanza nayo. Ili sehemu yake ipakiwe, lazima itoke kwenye tovuti yako.
- `field`: sehemu ya fomu kwa namba. Inatoa kitambulisho, jina na thamani.
- `name`: jina ambalo namba zinatumwa nalo.
- `value`: namba za kuanza nazo, kama maandishi au kama kutoka `read/1`.
- `aspect`: upana kwa urefu: `free`, `original`, au namba mbili, kama `16:9`.
- `aspects`: maumbo ya kuchagua, kama `~w(free 1:1 16:9)`, au ramani zenye `value` na `label`.
- `shape`: `rectangle` au `circle`.
- `width`: upana mkubwa kabisa wa matokeo, kwa pikseli.
- `format`: `jpeg`, `png` au `webp`.
- `quality`: ubora wa JPEG au WebP, kutoka 1 hadi 100.
- `min_width`, `min_height`: pikseli ngapi za picha lazima zibaki.
- `max_zoom`: picha inaweza kuja karibu kiasi gani.
- `tools`: zana zilizopo: `zoom`, `straighten`, `turn`, `flip` na `reset`.
- `guides`: mistari ya theluthi: kitu kinaposogea (`active`), wakati wote (`always`), au kamwe (`none`).
- `stage_class`: kwenye uwanja wa picha. `h-96` inauongeza urefu; kawaida ni `h-72`.
- `hint`: chini ya kitufe cha kuchagua picha.
- `apply_label`: kitufe kinachochukua sehemu iliyo kwenye fremu.
- `on_done`: jina la tukio au `%JS{}` sehemu ikichukuliwa, kama kufunga dirisha.
- `target`: `phx-target` ya `on_done`.
- `disabled`: inazima yote.
- `class`: kwenye elementi kuu.
- `rest`: sifa nyingine zinazopelekwa kwenye elementi kuu.

`cropped_image` ina `src`, `crop` (thamani ya sehemu ya fomu, au ramani kutoka `read/1`), `alt`, `class` na `rest`. Kivinjari bado kinapakua picha yote, kwa hiyo kwa ukurasa wenye picha nyingi tengeneza mafaili.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Tab` | Inakwenda kwenye picha, kisha kwenye zana |
| `ArrowLeft`, `ArrowRight`, `ArrowUp`, `ArrowDown` | Inasogeza picha nyuma ya fremu |
| `+`, `-` | Inaleta picha karibu au mbali |
| `Shift + ArrowLeft`, `Shift + ArrowRight` | Inafanya fremu kuwa nyembamba au pana, ukubwa wake ukiwa huru |
| `Shift + ArrowUp`, `Shift + ArrowDown` | Inafanya fremu kuwa fupi au ndefu, ukubwa wake ukiwa huru |
| `0` | Inaanza tena na picha yote |
