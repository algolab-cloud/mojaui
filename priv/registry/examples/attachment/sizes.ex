defmodule MojaUI.Examples.Attachment.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Sizes")

  def description,
    do: dgettext("examples", "default, sm and xs.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm flex-col gap-3 p-6">
      <.attachment class="w-full">
        <.attachment_media><.icon name="file-text" /></.attachment_media>
        <.attachment_content>
          <.attachment_title>{dgettext("examples", "Default size")}</.attachment_title>
          <.attachment_description>{"1.2 MB"}</.attachment_description>
        </.attachment_content>
      </.attachment>
      <.attachment size="sm" class="w-full">
        <.attachment_media><.icon name="file-text" /></.attachment_media>
        <.attachment_content>
          <.attachment_title>{dgettext("examples", "Small")}</.attachment_title>
          <.attachment_description>{"1.2 MB"}</.attachment_description>
        </.attachment_content>
      </.attachment>
      <.attachment size="xs" class="w-full">
        <.attachment_media><.icon name="file-text" /></.attachment_media>
        <.attachment_content>
          <.attachment_title>{dgettext("examples", "Extra small")}</.attachment_title>
          <.attachment_description>{"1.2 MB"}</.attachment_description>
        </.attachment_content>
      </.attachment>
    </div>
    """
  end
end
