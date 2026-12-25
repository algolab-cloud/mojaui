defmodule MojaUI.Examples.ScrollArea.Tags do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollArea

  @impl true
  def title, do: dgettext("examples", "Tags")

  @impl true
  def description,
    do: dgettext("examples", "A long list in a short box with its own scroll bar.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :tags, for(n <- 50..1//-1, do: "v1.2.0-beta.#{n}"))

    ~H"""
    <div id={@id} class="p-6">
      <.scroll_area
        id="scroll-tags"
        label={dgettext("examples", "Release tags")}
        class="h-72 w-48 rounded-md border"
      >
        <div class="p-4">
          <h2 class="mb-4 text-sm leading-none font-medium">{dgettext("examples", "Tags")}</h2>
          <ul>
            <li :for={tag <- @tags} class="border-b py-2 text-sm last:border-b-0">{tag}</li>
          </ul>
        </div>
      </.scroll_area>
    </div>
    """
  end
end
