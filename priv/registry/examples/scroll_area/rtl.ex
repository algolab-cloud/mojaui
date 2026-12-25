defmodule MojaUI.Examples.ScrollArea.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollArea

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The scroll bar moves to the left.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar">
      <.scroll_area id={"#{@id}-list"} label="المدن" class="h-56 w-48 rounded-md border">
        <ul class="p-4 text-sm">
          <li
            :for={
              city <- [
                "دار السلام",
                "دودوما",
                "أروشا",
                "مبيا",
                "موانزا",
                "تانغا",
                "موروغورو",
                "كيغوما",
                "طابورا",
                "سينغيدا"
              ]
            }
            class="border-b py-2"
          >
            {city}
          </li>
        </ul>
      </.scroll_area>
    </div>
    """
  end
end
