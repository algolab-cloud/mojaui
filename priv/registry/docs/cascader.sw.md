Uchaguzi kupitia ngazi kadhaa, kama mkoa, wilaya na kata.

Kimejengwa juu ya `popover` (`import "moja_ui/popover"`), na hook ndogo ya ndani kwa ngazi.

```heex
<.cascader
  id="place"
  name="place"
  levels={["Mkoa", "Wilaya", "Kata"]}
  options={[
    {"Dar es Salaam", "dar", [{"Ilala", "ilala", [{"Upanga", "upanga"}, {"Kariakoo", "kariakoo"}]}]},
    {"Zanzibar", "znz"}
  ]}
/>
```

Chaguo ni `{label, value}` au `{label, value, children}`, au map yenye `:label`, `:value`, `:children` na `:disabled`. Matawi si lazima yawe na kina sawa. Kubonyeza chaguo lenye watoto kunafungua ngazi inayofuata, na kitufe cha juu kinarudisha nyuma. Kubonyeza lisilo na watoto kunalichagua.

Utafutaji unaangalia ngazi zote kwa pamoja na unaonyesha kila tokeo ni la wapi.

`view="columns"` inaonyesha ngazi kando kwa kando, pale penye nafasi; kwenye simu zinabaki moja baada ya nyingine.

## Thamani

Fomu inapata `value` ya chaguo lililochaguliwa, na si ya ngazi za juu. Kwa hiyo kila thamani lazima iwe ya pekee katika mti mzima; mbili zinazofanana zinaleta `ArgumentError`. `path/2` inatoa chaguo zilizo njiani kuelekea thamani, kwa sentensi au ukaguzi:

```elixir
path(options, "upanga")
#=> [{"Dar es Salaam", "dar"}, {"Ilala", "ilala"}, {"Upanga", "upanga"}]
```

Thamani isiyo kwenye mti si thamani. Kwa `any_level` mkoa au wilaya nzima inaweza kuchaguliwa pia.

Mti unatumwa kwenye kivinjari mara moja, kwa hiyo unafaa kwa chaguo elfu kadhaa. Kwa zaidi, tafuta kwenye seva kwa `combobox`.

## Seva ndiyo inamiliki thamani

Thamani mpya kutoka kwenye seva inaonyeshwa bila tukio. Ngazi iliyofunguliwa na utafutaji ulioandikwa vinabaki wakati wa mabadiliko ya ukurasa. Kama seva inaweza kukataa chaguo, ongeza `data-moja-controlled`: kitufe kinarudi kwenye thamani ya seva ikiwa haikubadilika.

## Sifa

- `id`: inahitajika isipokuwa `field` ipo. Id za sehemu zinatokana nayo.
- `name`: jina ambalo thamani inatumwa kwalo. Kwa `field`, linatoka kwake.
- `value`: thamani ya chaguo lililochaguliwa. Kwa `field`, inatoka kwake.
- `field`: sehemu ya fomu, kama `@form[:ward]`. Inatoa id, jina, thamani na `aria-invalid`.
- `options`: `{label, value}`, `{label, value, children}`, au map. Tazama maandishi ya juu.
- `levels`: majina ya ngazi, kuanzia juu.
- `view`: ngazi moja baada ya nyingine, au kando kwa kando.
- `any_level`: huruhusu chaguo lenye watoto lichaguliwe lenyewe.
- `searchable`: huongeza utafutaji katika ngazi zote.
- `clearable`: huongeza kitufe kinachoondoa uchaguzi.
- `show`: kwenye kitufe: njia nzima hadi chaguo, au chaguo tu.
- `size`: urefu wa kitufe.
- `placeholder`: wakati hakuna kilichochaguliwa. Kawaida ni "Chagua chaguo".
- `label`: jina la kisoma skrini. Ndani ya `<.field>`, lebo yake inataja kitufe.
- `disabled`: imezimwa.
- `on_change`: jina la tukio au `%JS{}` nje ya fomu: `%{"id" => id, "value" => value, "path" => values}`.
- `target`: `phx-target` ya `on_change`.
- `class`: huunganishwa kwenye kitufe.
- `rest`: huwekwa kwenye mzizi: `aria-*`, `data-*`.

## Kibodi

Mtindo: Dialog (non-modal)

| Kitufe | Kitendo |
|---|---|
| `Enter`, `Space` | Kwenye kitufe: hufungua ngazi. Kwenye chaguo: hufungua ngazi yake, au hulichagua |
| `ArrowDown`, `ArrowUp` | Hupita kwenye chaguo, hata kutoka sehemu ya kutafuta |
| `ArrowRight` | Hufungua ngazi ya chaguo (`ArrowLeft` kwenye maandishi ya kulia kwenda kushoto) |
| `ArrowLeft`, `Backspace` | Kwenye chaguo: ngazi moja nyuma (`ArrowRight` kwenye maandishi ya kulia kwenda kushoto) |
| `Home`, `End` | Huenda kwenye chaguo la kwanza au la mwisho |
| `Escape` | Hufunga, bila badiliko |
