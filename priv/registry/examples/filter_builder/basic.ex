defmodule MojaUI.Examples.FilterBuilder.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterBuilder

  @invoices [
    %{number: "2041", tenant: "Amina Juma", status: "paid", amount: 450_000, due: "2026-10-05"},
    %{
      number: "2042",
      tenant: "Baraka Mushi",
      status: "overdue",
      amount: 320_000,
      due: "2026-10-05"
    },
    %{number: "2043", tenant: "Neema Paulo", status: "open", amount: 610_000, due: "2026-11-05"},
    %{number: "2044", tenant: "Juma Said", status: "overdue", amount: 275_000, due: "2026-11-05"},
    %{number: "2045", tenant: "Rehema Ally", status: "paid", amount: 540_000, due: "2026-12-05"}
  ]

  @impl true
  def title, do: dgettext("examples", "Invoices")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "Add a filter, press a chip to change it, and choose between all and any. The server filters the list."
      )

  @impl true
  def tick?, do: true

  @impl true
  def mount(socket) do
    first = %{"id" => "first", "field" => "status", "operator" => "is", "value" => "overdue"}
    {:ok, assign(socket, filter: %{"match" => "all", "filters" => [first]}, tick: 0)}
  end

  @impl true
  def handle_event("filter", params, socket),
    do: {:noreply, assign(socket, filter: cast(params, fields()))}

  defp fields do
    [
      %{id: "tenant", label: dgettext("examples", "Tenant"), type: "text", icon: "user"},
      %{
        id: "status",
        label: dgettext("examples", "Status"),
        type: "select",
        icon: "circle-dashed",
        operators: ~w(is is_not any_of),
        options: Enum.map(~w(paid open overdue), &{status(&1), &1})
      },
      %{
        id: "amount",
        label: dgettext("examples", "Amount"),
        type: "number",
        icon: "calculator",
        unit: "TZS",
        format: &money/1
      },
      %{id: "due", label: dgettext("examples", "Due date"), type: "date", icon: "calendar"}
    ]
  end

  defp status("paid"), do: dgettext("examples", "Paid")
  defp status("open"), do: dgettext("examples", "Not paid yet")
  defp status("overdue"), do: dgettext("examples", "Overdue")

  # In an app this is a query; here the list is in memory.
  defp keep?(_invoice, %{"filters" => []}), do: true

  defp keep?(invoice, %{"match" => "any", "filters" => filters}),
    do: Enum.any?(filters, &fits?(invoice, &1))

  defp keep?(invoice, %{"filters" => filters}), do: Enum.all?(filters, &fits?(invoice, &1))

  defp fits?(invoice, %{"field" => "tenant", "operator" => operator, "value" => value}),
    do: compare(operator, String.downcase(invoice.tenant), value && String.downcase(value))

  defp fits?(invoice, %{"field" => "amount", "operator" => operator, "value" => value}),
    do: compare(operator, invoice.amount, number(value))

  defp fits?(invoice, %{"field" => field, "operator" => operator, "value" => value}),
    do: compare(operator, Map.fetch!(invoice, String.to_existing_atom(field)), value)

  defp compare("is", have, value), do: have == value
  defp compare("is_not", have, value), do: have != value
  defp compare("contains", have, value), do: String.contains?(have, value)
  defp compare("not_contains", have, value), do: not String.contains?(have, value)
  defp compare("starts_with", have, value), do: String.starts_with?(have, value)
  defp compare("any_of", have, values), do: have in values
  defp compare(operator, have, value) when operator in ~w(more after), do: have > value
  defp compare(operator, have, value) when operator in ~w(less before), do: have < value
  defp compare("between", have, [low, high]), do: have >= low and have <= high
  defp compare("empty", have, _value), do: have in [nil, ""]
  defp compare("not_empty", have, _value), do: have not in [nil, ""]

  defp number(values) when is_list(values), do: Enum.map(values, &number/1)
  defp number(nil), do: nil
  defp number(value), do: value |> Float.parse() |> elem(0)

  defp money(value) do
    value
    |> number()
    |> round()
    |> Integer.to_string()
    |> String.replace(~r/(?<=\d)(?=(\d{3})+$)/, ",")
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        fields: fields(),
        invoices: Enum.filter(@invoices, &keep?(&1, assigns.filter))
      )

    ~H"""
    <div id={@id} data-tick={@tick} class="grid w-full max-w-2xl gap-4">
      <.filter_builder
        id="invoices-filter"
        fields={@fields}
        value={@filter}
        on_change="filter"
        target={@myself}
      />
      <ul id="invoices" class="divide-y rounded-lg border text-sm">
        <li :for={invoice <- @invoices} class="flex items-center gap-4 px-4 py-2.5">
          <span class="text-muted-foreground tabular-nums">{invoice.number}</span>
          <span class="flex-1 truncate font-medium">{invoice.tenant}</span>
          <span class="text-muted-foreground max-sm:hidden">{status(invoice.status)}</span>
          <span class="tabular-nums">{money("#{invoice.amount}")}</span>
        </li>
        <li :if={@invoices == []} class="px-4 py-6 text-center text-muted-foreground">
          {dgettext("examples", "No invoice fits these filters.")}
        </li>
      </ul>
    </div>
    """
  end
end
