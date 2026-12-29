defmodule MojaUI.Examples.Cascader.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Cascader

  @places [
    {"القاهرة", "cairo", [{"المعادي", "maadi"}, {"الزمالك", "zamalek"}]},
    {"الإسكندرية", "alexandria", [{"سموحة", "smouha"}, {"المنتزه", "montaza"}]}
  ]

  @impl true
  def title, do: dgettext("examples", "Right to left")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The arrows turn: the left one goes into a level, the right one leads back."
      )

  @impl true
  def render(assigns) do
    assigns = assign(assigns, places: @places)

    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-xs">
      <.cascader
        id="rtl-place"
        options={@places}
        levels={["المنطقة", "الحي"]}
        placeholder="اختر الحي"
        label="الحي"
      />
    </div>
    """
  end
end
