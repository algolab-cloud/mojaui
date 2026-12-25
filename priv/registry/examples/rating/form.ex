defmodule MojaUI.Examples.Rating.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Rating

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "In a form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "In a form checked by the server.")

  @impl true
  def mount(socket) do
    {:ok, assign(socket, tick: 0, sent: nil, form: to_form(%{"score" => ""}, as: "visit"))}
  end

  @impl true
  def handle_event("validate", %{"visit" => params}, socket) do
    {:noreply, assign(socket, sent: nil, form: changed_form(params))}
  end

  def handle_event("save", %{"visit" => params}, socket) do
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)
    sent = if errors(params) == [], do: params["score"]

    {:noreply, assign(socket, sent: sent, form: changed_form(params))}
  end

  defp changed_form(params), do: to_form(params, as: "visit", errors: errors(params))

  defp errors(%{"score" => ""}), do: [score: {"can't be blank", []}]
  defp errors(_params), do: []

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-4"
      >
        <.field :let={c} field={@form[:score]} label={dgettext("examples", "Your visit")}>
          <.rating {c} clearable aria-labelledby={"#{c.id}-label"} />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Send")}</.button>
        <p :if={@sent} id={"#{@id}-sent"} role="status" class="text-sm font-medium">
          {dgettext("examples", "Sent:")} {@sent}
        </p>
      </.form>
    </div>
    """
  end
end
