defmodule MojaUI.Examples.Attachment.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The media moves to the right and the actions to the left.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-sm p-6">
      <.attachment class="w-full">
        <.attachment_media><.icon name="file-text" /></.attachment_media>
        <.attachment_content>
          <.attachment_title>{"contract.pdf"}</.attachment_title>
          <.attachment_description>{"1.2 MB"}</.attachment_description>
        </.attachment_content>
        <.attachment_actions>
          <.attachment_action label={dgettext("examples", "Remove")}>
            <.icon name="x" />
          </.attachment_action>
        </.attachment_actions>
      </.attachment>
    </div>
    """
  end
end
