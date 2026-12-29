defmodule MojaUI.Examples.NativeSelect.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.NativeSelect

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Looks")

  @impl MojaUIDocs.Example
  def description, do: dgettext("examples", "The looks of an input.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-outline"}>{dgettext("examples", "Outline")}</.label>
        <.native_select
          id={"#{@id}-outline"}
          name="outline"
          variant="outline"
          options={[
            {dgettext("examples", "Cash"), "cash"},
            {dgettext("examples", "Card"), "card"}
          ]}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-filled"}>{dgettext("examples", "Filled")}</.label>
        <.native_select
          id={"#{@id}-filled"}
          name="filled"
          variant="filled"
          options={[
            {dgettext("examples", "Cash"), "cash"},
            {dgettext("examples", "Card"), "card"}
          ]}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-underline"}>{dgettext("examples", "Underline")}</.label>
        <.native_select
          id={"#{@id}-underline"}
          name="underline"
          variant="underline"
          options={[
            {dgettext("examples", "Cash"), "cash"},
            {dgettext("examples", "Card"), "card"}
          ]}
        />
      </div>
    </div>
    """
  end
end
