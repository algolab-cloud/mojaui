defmodule MojaUI.Examples.Message.Actions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Message

  def title, do: dgettext("examples", "Actions")

  def description,
    do: dgettext("examples", "Buttons under a reply, each with its own name.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.message>
        <.message_content>
          <.bubble variant="ghost">
            <.bubble_content>
              {dgettext("examples", "Your order can be changed until 17:00 today.")}
            </.bubble_content>
          </.bubble>
          <.message_footer>
            <.button variant="ghost" size="icon-sm" label={dgettext("examples", "Copy reply")}><.icon name="copy" /></.button>
            <.button variant="ghost" size="icon-sm" label={dgettext("examples", "Write it again")}><.icon name="rotate-ccw" /></.button>
          </.message_footer>
        </.message_content>
      </.message>
    </div>
    """
  end
end
