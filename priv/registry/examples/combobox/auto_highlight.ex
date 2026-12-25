defmodule MojaUI.Examples.Combobox.AutoHighlight do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox

  def title, do: dgettext("examples", "First match")

  def description,
    do:
      dgettext(
        "examples",
        "The first field marks the first match, so Enter takes it. The second waits for the arrow keys."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-xs flex-col gap-4 p-6">
      <.combobox
        :for={{id, auto} <- [{"highlight-on", true}, {"highlight-off", false}]}
        id={id}
        name={id}
        variant="input"
        auto_highlight={auto}
        label={
          if auto,
            do: dgettext("examples", "Marks the first match"),
            else: dgettext("examples", "Marks nothing by itself")
        }
        placeholder={
          if auto,
            do: dgettext("examples", "Marks the first match"),
            else: dgettext("examples", "Marks nothing by itself")
        }
        options={[
          {dgettext("examples", "Coffee"), "coffee"},
          {dgettext("examples", "Tea"), "tea"},
          {dgettext("examples", "Water"), "water"},
          {dgettext("examples", "Juice"), "juice"}
        ]}
      />
    </div>
    """
  end
end
