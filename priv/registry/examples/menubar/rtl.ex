defmodule MojaUI.Examples.Menubar.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Menubar

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Menus open from the right and arrow keys follow the direction.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex justify-center">
      <.menubar id={"#{@id}-bar"} label="المستند" class="w-fit">
        <.menubar_menu>
          <.menubar_trigger id={"#{@id}-file"}>{"ملف"}</.menubar_trigger>
          <.menubar_content>
            <.menubar_item>{"حفظ"}</.menubar_item>
            <.menubar_item>{"طباعة"}</.menubar_item>
          </.menubar_content>
        </.menubar_menu>
        <.menubar_menu>
          <.menubar_trigger id={"#{@id}-edit"}>{"تحرير"}</.menubar_trigger>
          <.menubar_content>
            <.menubar_item>{"نسخ"}</.menubar_item>
          </.menubar_content>
        </.menubar_menu>
      </.menubar>
    </div>
    """
  end
end
