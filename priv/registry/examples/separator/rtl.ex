defmodule MojaUI.Examples.Separator.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Separator

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The line needs no change.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-sm text-sm">
      <p class="font-medium">{"مركز المساعدة"}</p>
      <p class="text-muted-foreground">{"إجابات قصيرة."}</p>
      <.separator class="my-4" />
      <p>{"اتصل بنا في أي وقت."}</p>
    </div>
    """
  end
end
