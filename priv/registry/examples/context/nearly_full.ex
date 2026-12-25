defmodule MojaUI.Examples.Context.NearlyFull do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Progress

  def title, do: dgettext("examples", "Nearly full")

  def description,
    do:
      dgettext(
        "examples",
        "Near the limit, say so on the page and offer what helps, before an answer is cut off."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, percent: 94)}

  @impl true
  def handle_event("shorten", _params, socket), do: {:noreply, assign(socket, percent: 21)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-3 text-sm">
      <div class="flex items-center justify-between gap-4">
        <p role="status">
          {if @percent > 90,
            do:
              dgettext("examples", "The conversation is nearly full: %{percent}%", percent: @percent),
            else: dgettext("examples", "There is room again: %{percent}% is used", percent: @percent)}
        </p>
        <.button
          variant="outline"
          size="sm"
          disabled={@percent <= 90}
          phx-click="shorten"
          phx-target={@myself}
        >
          {dgettext("examples", "Shorten it")}
        </.button>
      </div>
      <.progress value={@percent} label={dgettext("examples", "Context used")} />
      <p class="text-muted-foreground">
        {dgettext(
          "examples",
          "The assistant sums up the older messages. You can still read them all."
        )}
      </p>
    </div>
    """
  end
end
