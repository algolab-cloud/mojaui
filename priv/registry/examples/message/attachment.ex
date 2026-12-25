defmodule MojaUI.Examples.Message.Attachment do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Bubble
  import MojaUI.Components.Icon
  import MojaUI.Components.Message

  def title, do: dgettext("examples", "Attachment")

  def description,
    do: dgettext("examples", "A file sent with a message.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.message align="end">
        <.message_content>
          <.attachment>
            <.attachment_media><.icon name="file-text" /></.attachment_media>
            <.attachment_content>
              <.attachment_title>{dgettext("examples", "receipt-1042.pdf")}</.attachment_title>
              <.attachment_description>{"PDF · 120 KB"}</.attachment_description>
            </.attachment_content>
          </.attachment>
          <.bubble>
            <.bubble_content>{dgettext("examples", "Here is the receipt.")}</.bubble_content>
          </.bubble>
        </.message_content>
      </.message>
    </div>
    """
  end
end
