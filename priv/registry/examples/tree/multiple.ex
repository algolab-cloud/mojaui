defmodule MojaUI.Examples.Tree.Multiple do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Tree

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Several choices in a form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Several items ticked and sent with a form.")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{"areas" => ["read"]}, as: "role") end)
     |> assign_new(:saved, fn -> nil end)}
  end

  @impl true
  def handle_event("validate", %{"role" => params}, socket),
    do: {:noreply, assign(socket, form: role_form(params))}

  def handle_event("save", %{"role" => params}, socket) do
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    {:noreply, assign(socket, form: role_form(params), saved: saved(chosen(params)))}
  end

  def handle_event("all", _params, socket),
    do: {:noreply, assign(socket, form: role_form(%{"areas" => ~w(read write money)}))}

  defp saved([]), do: nil

  defp saved(values) do
    names =
      for item <- items(),
          leaf <- Map.get(item, :children, [item]),
          into: %{},
          do: {leaf.value, leaf.label}

    Enum.map_join(values, ", ", &names[&1])
  end

  defp chosen(params), do: params |> Map.get("areas", []) |> Enum.reject(&(&1 == ""))

  defp role_form(params) do
    errors = if chosen(params) == [], do: [areas: {"choose at least one", []}], else: []
    to_form(params, as: "role", errors: errors)
  end

  defp items do
    [
      %{
        value: "records",
        label: dgettext("examples", "Records"),
        children: [
          %{value: "read", label: dgettext("examples", "Read")},
          %{value: "write", label: dgettext("examples", "Change")}
        ]
      },
      %{value: "money", label: dgettext("examples", "Payments")}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs">
      <.form
        for={@form}
        id="tree-form"
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-4"
      >
        <.field
          :let={c}
          field={@form[:areas]}
          id="tree-areas"
          label={dgettext("examples", "What this role may do")}
        >
          <.tree
            id={c.id}
            name={c.name}
            value={c.value}
            aria-describedby={c[:"aria-describedby"]}
            aria-invalid={c[:"aria-invalid"]}
            label={dgettext("examples", "What this role may do")}
            choice="multiple"
            items={items()}
          />
        </.field>
        <div class="flex gap-2">
          <.button type="submit">{dgettext("examples", "Save")}</.button>
          <.button type="button" id="tree-all" variant="outline" phx-click="all" phx-target={@myself}>
            {dgettext("examples", "Choose all")}
          </.button>
        </div>
        <p :if={@saved} class="text-sm text-muted-foreground">
          {dgettext("examples", "Saved:")} <span id="tree-saved">{@saved}</span>
        </p>
      </.form>
    </div>
    """
  end
end
