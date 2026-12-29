Vichujio ambavyo mtu anaviunda: sehemu, kilinganishi na thamani, hatua moja baada ya nyingine.

Kimejengwa juu ya `popover` (`import "moja_ui/popover"`), na hook ndogo ya ndani kwa hatua.

```heex
<.filter_builder id="invoices-filter" fields={fields()} value={@filter} on_change="filter" />
```

```elixir
def fields do
  [
    %{id: "tenant", label: "Mpangaji", type: "text"},
    %{id: "status", label: "Hali", type: "select", options: [{"Imelipwa", "paid"}, {"Imechelewa", "overdue"}]},
    %{id: "amount", label: "Kiasi", type: "number"},
    %{id: "due", label: "Tarehe ya mwisho", type: "date"}
  ]
end
```

"Ongeza kichujio" inauliza sehemu, kisha kilinganishi, kisha thamani. Kila kichujio kinakuwa lebo: kuibonyeza kunaibadilisha, msalaba unaiondoa. Kukiwa na vichujio viwili au zaidi, orodha inasema kama vyote lazima vilingane, au chochote.

Pale kichujio ni uchaguzi mmoja tu, `filter_chip` ni rahisi zaidi.

## Tukio

Kila badiliko linatuma tukio moja lenye kila kitu, kama data ya kawaida:

```elixir
%{
  "id" => "invoices-filter",
  "match" => "all",
  "filters" => [
    %{"id" => "f1", "field" => "status", "operator" => "any_of", "value" => ["paid", "overdue"]},
    %{"id" => "f2", "field" => "amount", "operator" => "between", "value" => ["100", "500"]}
  ]
}
```

Linatoka kwenye kivinjari, kwa hiyo lipitishe `cast/2` kwanza. Hiyo inaondoa kichujio chenye sehemu, kilinganishi, chaguo, namba au tarehe isiyo yako, na kupanga masafa kwa mpangilio sahihi. Inachorudisha ndicho `value` ya kuhifadhi, kuweka kwenye URL, au kugeuza kuwa hoja:

```elixir
def handle_event("filter", params, socket) do
  {:noreply, assign(socket, :filter, cast(params, fields()))}
end
```

Lebo ni kile ambacho seva inashikilia. Kichujio ambacho inakiacha hakionyeshwi.

## Sehemu

Sehemu ni map yenye `:id`, `:label` na `:type` (`text`, `number`, `date`, `select` au `boolean`), na ukipenda:

- `:options` kwa `select`: maandishi, au `{label, value}`
- `:operators`: vya kutoa, badala ya vyote vinavyofaa aina hiyo
- `:icon`: jina la ikoni
- `:unit`: maandishi baada ya namba, kama sarafu
- `:format`: function inayoandika namba au tarehe kwenye lebo

Vilinganishi ni `is`, `is_not`, `contains`, `not_contains`, `starts_with`, `more`, `less`, `before`, `after`, `between` (thamani mbili), `any_of`, `none_of` (orodha), `empty` na `not_empty` (bila thamani).

## Sifa

- `id`: inahitajika.
- `fields`: sehemu zinazoweza kuchujwa, kama map. Tazama "Sehemu".
- `value`: kile `cast/2` ilichorudisha: `%{"match" => "all", "filters" => [...]}`.
- `on_change`: jina la tukio au `%JS{}`; hupokea vichujio vyote na `match`, baada ya kila badiliko.
- `target`: `phx-target` ya `on_change`.
- `size`: urefu wa lebo: pikseli 28 au 32.
- `match`: hutoa "zote" au "yoyote" kukiwa na vichujio viwili au zaidi.
- `clearable`: huongeza kitufe kinachoondoa vichujio vyote.
- `add_text`: maandishi ya kitufe. Kawaida ni "Ongeza kichujio".
- `label`: jina la kisoma skrini. Kawaida ni "Vichujio".
- `disabled`: imezimwa.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

## Kibodi

Mtindo: Dialog (non-modal)

| Kitufe | Kitendo |
|---|---|
| `Enter`, `Space` | Kwenye lebo au "Ongeza kichujio": hufungua hatua. Kwenye chaguo: hulichukua |
| `ArrowDown`, `ArrowUp` | Hupita kwenye chaguo za hatua |
| `Enter` | Kwenye thamani: hutumia kichujio |
| `Delete`, `Backspace` | Kwenye lebo: huondoa kichujio |
| `Escape` | Hufunga hatua, bila badiliko |
