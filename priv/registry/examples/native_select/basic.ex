defmodule MojaUI.Examples.NativeSelect.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.NativeSelect

  def title, do: dgettext("examples", "Native select")

  def description,
    do: dgettext("examples", "The browser's own select in shadcn's box.")

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :fruits, [
        {dgettext("examples", "Apple"), "apple"},
        {dgettext("examples", "Banana"), "banana"},
        {dgettext("examples", "Mango"), "mango"},
        {dgettext("examples", "Orange"), "orange"}
      ])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-fruit"}>{dgettext("examples", "Fruit")}</.label>
        <.native_select
          id={"#{@id}-fruit"}
          name="fruit"
          options={@fruits}
          prompt={dgettext("examples", "Choose a fruit")}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-small"}>{dgettext("examples", "Small")}</.label>
        <.native_select
          id={"#{@id}-small"}
          name="small"
          size="sm"
          value="banana"
          options={@fruits}
        />
      </div>
    </div>
    """
  end
end
