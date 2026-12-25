defmodule MojaUI.Examples.Message.Group do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Message

  def title, do: dgettext("examples", "Group")

  def description,
    do: dgettext("examples", "Several messages from one sender stay close together.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.message_group>
        <.message :for={
          text <- [
            dgettext("examples", "The parcel left this morning."),
            dgettext("examples", "The driver will call first."),
            dgettext("examples", "Keep your receipt ready.")
          ]
        }>
          <.message_content>
            <.bubble variant="muted">
              <.bubble_content>{text}</.bubble_content>
            </.bubble>
          </.message_content>
        </.message>
      </.message_group>
    </div>
    """
  end
end
