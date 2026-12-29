defmodule MojaUI.Examples.FileType.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileType

  @impl true
  def title, do: dgettext("examples", "Right to left")

  @impl true
  def description,
    do: dgettext("examples", "The icon stands before the name on the other side.")

  @impl true
  def render(assigns) do
    ~H"""
    <ul id={@id} dir="rtl" lang="ar" class="grid gap-3 text-sm">
      <li class="flex items-center gap-3"><.file_type name="lease.pdf" />{"عقد الإيجار"}</li>
      <li class="flex items-center gap-3"><.file_type name="rent.xlsx" />{"الإيجار الشهري"}</li>
      <li class="flex items-center gap-3"><.file_type name="roof.jpg" />{"صورة السقف"}</li>
    </ul>
    """
  end
end
