defmodule MojaUI.Examples.Slider.Range do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Slider

  def title, do: dgettext("examples", "With its value")

  def description,
    do: dgettext("examples", "The number above the slider comes from the server with every move.")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{"budget" => "250"}, as: "plan") end)}
  end

  # The browser has nothing to show the number with, so the server does: every
  # move of the thumb is a `phx-change`, and the page renders the value it sent.
  @impl true
  def handle_event("change", %{"plan" => params}, socket) do
    {:noreply, assign(socket, :form, to_form(params, as: "plan"))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="change"
        phx-target={@myself}
        class="grid gap-4"
      >
        <div class="flex items-center justify-between gap-4">
          <.label for={"#{@id}-budget"}>{dgettext("examples", "Budget")}</.label>
          <output
            id={"#{@id}-output"}
            for={"#{@id}-budget"}
            class="text-sm text-muted-foreground tabular-nums"
          >
            {@form[:budget].value}
          </output>
        </div>
        <.slider
          field={@form[:budget]}
          id={"#{@id}-budget"}
          min={0}
          max={500}
          step={10}
        />
      </.form>
    </div>
    """
  end
end
