defmodule MojaUI.Examples.Separator.Horizontal do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Separator

  def title, do: dgettext("examples", "Horizontal")

  def description,
    do: dgettext("examples", "A thin line between blocks of text.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <div class="space-y-1">
        <h4 class="text-sm leading-none font-medium">{dgettext("examples", "Component library")}</h4>
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "An open-source set of LiveView components.")}
        </p>
      </div>
      <.separator class="my-4" />
      <div class="text-sm">
        {dgettext("examples", "Read the docs, copy a component, make it yours.")}
      </div>
    </div>
    """
  end
end
