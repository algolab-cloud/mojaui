defmodule MojaUI.Examples.Button.Icon do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Icon")

  def description,
    do: dgettext("examples", "Square buttons with an icon alone. Each needs a `label`.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-6 p-6">
      <div class="flex flex-wrap items-center gap-4">
        <.button size="icon-xs" variant="outline" label={dgettext("examples", "Add item")}>
          <.icon name="plus" />
        </.button>
        <.button size="icon-sm" variant="outline" label={dgettext("examples", "Add item")}>
          <.icon name="plus" />
        </.button>
        <.button size="icon" variant="outline" label={dgettext("examples", "Add item")}>
          <.icon name="plus" />
        </.button>
        <.button size="icon-lg" variant="outline" label={dgettext("examples", "Add item")}>
          <.icon name="plus" />
        </.button>
        <.button size="icon" variant="ghost" label={dgettext("examples", "More options")}>
          <.icon name="ellipsis" />
        </.button>
      </div>
      <div class="flex flex-wrap items-center gap-4">
        <.button>
          <.icon name="plus" />
          {dgettext("examples", "New item")}
        </.button>
        <.button variant="secondary">
          {dgettext("examples", "Next")}
          <.icon name="arrow-right" class="rtl:-scale-x-100" />
        </.button>
      </div>
    </div>
    """
  end
end
