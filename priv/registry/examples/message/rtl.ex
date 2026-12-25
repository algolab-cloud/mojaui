defmodule MojaUI.Examples.Message.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Message

  def title, do: dgettext("examples", "Right to left")

  def description,
    do:
      dgettext(
        "examples",
        "The other person's messages start at the right, yours end at the left."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex w-full max-w-md flex-col gap-4">
      <.message>
        <.message_content>
          <.bubble variant="muted">
            <.bubble_content>{"هل المتجر مفتوح يوم الأحد؟"}</.bubble_content>
          </.bubble>
        </.message_content>
      </.message>
      <.message align="end">
        <.message_content>
          <.bubble>
            <.bubble_content>{"نعم، من العاشرة."}</.bubble_content>
          </.bubble>
        </.message_content>
      </.message>
    </div>
    """
  end
end
