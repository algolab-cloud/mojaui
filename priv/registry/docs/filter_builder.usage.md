## Usage

```heex
<.filter_builder
  id="invoices-filter"
  fields={[
    %{id: "tenant", label: "Tenant", type: "text"},
    %{id: "status", label: "Status", type: "select", options: [{"Paid", "paid"}, {"Overdue", "overdue"}]},
    %{id: "amount", label: "Amount", type: "number", unit: "TZS"}
  ]}
  value={@filter}
  on_change="filter"
/>
```

Keep the fields in one function, since the event needs them too.

```elixir
def handle_event("filter", params, socket) do
  {:noreply, assign(socket, :filter, cast(params, fields()))}
end
```

## Keep what cast gives back

The chips show what the server holds. If the event does not assign the new `value`, a filter does not appear. `cast/2` drops every field, operator and value that is not yours, so never build a query from the raw params.

## One fixed choice

For a filter with one field and a short list, `filter_chip/1` is simpler.
