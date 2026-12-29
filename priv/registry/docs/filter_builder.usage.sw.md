## Matumizi

```heex
<.filter_builder
  id="invoices-filter"
  fields={[
    %{id: "tenant", label: "Mpangaji", type: "text"},
    %{id: "status", label: "Hali", type: "select", options: [{"Imelipwa", "paid"}, {"Imechelewa", "overdue"}]},
    %{id: "amount", label: "Kiasi", type: "number", unit: "TZS"}
  ]}
  value={@filter}
  on_change="filter"
/>
```

Weka sehemu za kuchuja kwenye function moja, kwa sababu tukio linazihitaji pia.

```elixir
def handle_event("filter", params, socket) do
  {:noreply, assign(socket, :filter, cast(params, fields()))}
end
```

## Hifadhi kinachorudishwa na cast

Vichujio vinavyoonekana ni vile ambavyo seva inavyo. Tukio lisipoweka `value` mpya, kichujio hakionekani. `cast/2` inaondoa kila sehemu, kiendeshi na thamani isiyo yako, kwa hiyo usitengeneze query kutoka kwenye params ghafi.

## Chaguo moja lisilobadilika

Kwa kichujio chenye sehemu moja na orodha fupi, `filter_chip/1` ni rahisi zaidi.
