defmodule MojaUI.Examples.Select.Filter do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Select

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "An All option, and an error")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A select that filters a list on the page.")

  @impl true
  def mount(socket) do
    {:ok, assign(socket, tick: 0, form: to_form(%{"status" => "paid", "method" => nil}))}
  end

  @impl true
  def handle_event("change", params, socket) do
    params = Map.merge(socket.assigns.form.params, Map.take(params, ["status", "method"]))
    {:noreply, assign(socket, :form, with_errors(params))}
  end

  def handle_event("reset", _params, socket) do
    params = Map.put(socket.assigns.form.params, "status", "")
    {:noreply, assign(socket, :form, with_errors(params))}
  end

  # Cash needs a paid order: an error that comes and goes with the values.
  defp with_errors(%{"method" => "cash", "status" => status} = params) when status != "paid" do
    to_form(params, errors: [method: {dgettext("examples", "Cash is only for paid orders"), []}])
  end

  defp with_errors(params), do: to_form(params)

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.form
        for={@form}
        id="filter-form"
        phx-change="change"
        phx-auto-recover="ignore"
        phx-target={@myself}
        class="grid w-full max-w-sm gap-6"
      >
        <.field :let={f} field={@form[:status]} label={dgettext("examples", "Status")}>
          <.select
            {f}
            options={[
              {dgettext("examples", "All"), ""},
              {dgettext("examples", "Paid"), "paid"},
              {dgettext("examples", "Not paid"), "unpaid"}
            ]}
          />
        </.field>
        <.field :let={f} field={@form[:method]} label={dgettext("examples", "Payment")}>
          <.select
            {f}
            options={[
              {dgettext("examples", "Cash"), "cash"},
              {dgettext("examples", "Card"), "card"}
            ]}
          />
        </.field>
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "Chosen on the server:")}
          <span id="filter-chosen" class="font-medium text-foreground">{inspect(
            @form.params["status"]
          )}</span>
        </p>
        <.button id="filter-reset" phx-click="reset" phx-target={@myself} variant="outline">
          {dgettext("examples", "Show all")}
        </.button>
      </.form>
    </div>
    """
  end
end
