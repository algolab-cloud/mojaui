defmodule MojaUI.Examples.Textarea.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Writing starts at the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="grid w-full max-w-sm gap-2">
      <.label for={"#{@id}-note"}>{"ملاحظة"}</.label>
      <.textarea id={"#{@id}-note"} name="note_ar" placeholder="اكتب ملاحظتك" />
    </div>
    """
  end
end
