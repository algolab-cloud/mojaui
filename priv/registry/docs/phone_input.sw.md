Namba ya simu yenye orodha ya nchi inayotafutika, inayoonyeshwa kwa makundi na kutumwa kwa mfumo wa kimataifa.

Daraja C kupitia vilivyomo: `popover` yenye `command` kwa ajili ya nchi, na hook yetu (`.PhoneInput`) kwa ajili ya namba.

```heex
<.field :let={c} field={@form[:phone]} label="Namba ya simu">
  <.phone_input {c} />
</.field>
```

`default_country` (`"TZ"`, yaani `+255`) huchaguliwa uga ukiwa mtupu na huorodheshwa kwanza. `countries` hupunguza orodha kwa mpangilio wako. Orodha ni jedwali dogo ndani ya kijenzi, bila bendera.

Seva hupokea E.164 (`"+255712345678"`) kupitia `<input hidden>`. Namba inaweza kuanza na `0` ya ndani au na `+` na msimbo wa nchi. Namba yenye urefu usiowezekana hutumwa kama `""`; kijenzi hueleza tatizo na fomu haitumwi nayo. Kinachokaguliwa ni urefu, si kama namba ipo.

`value` hufika kupitia `data-moja-value` bila tukio, na alichoandika mtu hubaki seva inaposasisha ukurasa.

## Sifa

### phone_input

- `id`: id ya sehemu ya namba. Inahitajika kama hakuna `field`.
- `field`: uga wa fomu, unatoa id, jina, thamani na makosa.
- `name`: jina ambalo namba hutumwa nalo.
- `value`: namba kwa mfumo wa E.164, au `nil`.
- `default_country`: msimbo wa herufi mbili unaochaguliwa uga ukiwa mtupu.
- `countries`: misimbo ya nchi za kuorodhesha, kwa mpangilio.
- `size`: `default` au `sm`.
- `disabled`: huzima sehemu na kitufe.
- `required`: namba lazima ijazwe.
- `class`: huunganishwa na madarasa ya kisanduku.
- `rest`: sifa zinazopelekwa kwenye sehemu ya namba.

## Kibodi

Mtindo: Combobox

| Kitufe | Kitendo |
| --- | --- |
| `Enter`, `Space` | Kwenye kitufe cha nchi: hufungua orodha, sehemu ya kutafuta ikiwa imechaguliwa |
| Printable characters | Kwenye sehemu ya kutafuta: huchuja nchi kwa jina au msimbo |
| `ArrowDown`, `ArrowUp` | Husogeza mwangaza kwa nchi inayofuata au iliyotangulia |
| `Enter` | Huchagua nchi na kuhamia kwenye namba |
| `Escape` | Hufunga orodha na kurudi kwenye kitufe |
