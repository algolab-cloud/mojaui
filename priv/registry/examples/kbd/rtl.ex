defmodule MojaUI.Examples.Kbd.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kbd

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Key names stay as printed while the sentence runs right to left.")

  @impl true
  def render(assigns) do
    ~H"""
    <p id={@id} dir="rtl" lang="ar" class="text-sm text-muted-foreground">
      {"للحفظ اضغط"}
      <.kbd_group>
        <.kbd>{"Ctrl"}</.kbd><.kbd>{"S"}</.kbd>
      </.kbd_group>
    </p>
    """
  end
end
