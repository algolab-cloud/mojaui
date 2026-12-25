defmodule MojaUI.Examples.Rating.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Rating

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Give a rating")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Stars you can press or move through with the arrow keys.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-4">
      <div class="grid gap-1">
        <span class="text-sm font-medium">{dgettext("examples", "The room")}</span>
        <.rating id={"#{@id}-room"} name="room" label={dgettext("examples", "The room")} />
      </div>
      <div class="grid gap-1">
        <span class="text-sm font-medium">{dgettext("examples", "The food")}</span>
        <.rating
          id={"#{@id}-food"}
          name="food"
          value={3}
          clearable
          label={dgettext("examples", "The food")}
        />
      </div>
      <div class="grid gap-1">
        <span class="text-sm font-medium">{dgettext("examples", "Ease, 1 to 10")}</span>
        <.rating
          id={"#{@id}-ease"}
          name="ease"
          value={7}
          max={10}
          size="sm"
          label={dgettext("examples", "Ease, 1 to 10")}
        />
      </div>
      <div class="grid gap-1">
        <span class="text-sm font-medium">{dgettext("examples", "Disabled")}</span>
        <.rating
          id={"#{@id}-off"}
          name="off"
          value={2}
          disabled
          label={dgettext("examples", "Disabled")}
        />
      </div>
    </div>
    """
  end
end
