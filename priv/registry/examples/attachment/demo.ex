defmodule MojaUI.Examples.Attachment.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Icon
  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Files in a message")

  def description,
    do:
      dgettext(
        "examples",
        "Files a person is about to send: each shows its state and can be removed."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-3 p-6">
      <.attachment class="w-full">
        <.attachment_media><.icon name="file-text" /></.attachment_media>
        <.attachment_content>
          <.attachment_title>{"site-survey.pdf"}</.attachment_title>
          <.attachment_description>{"2.4 MB"}</.attachment_description>
        </.attachment_content>
        <.attachment_actions>
          <.attachment_action label={dgettext("examples", "Remove site-survey.pdf")}>
            <.icon name="x" />
          </.attachment_action>
        </.attachment_actions>
      </.attachment>
      <.attachment class="w-full">
        <.attachment_media><.icon name="image" /></.attachment_media>
        <.attachment_content>
          <.attachment_title>{"entrance-photo.jpg"}</.attachment_title>
          <.attachment_description>{"860 KB"}</.attachment_description>
        </.attachment_content>
        <.attachment_actions>
          <.attachment_action label={dgettext("examples", "Remove entrance-photo.jpg")}>
            <.icon name="x" />
          </.attachment_action>
        </.attachment_actions>
      </.attachment>
      <.attachment state="uploading" class="w-full">
        <.attachment_media><.spinner /></.attachment_media>
        <.attachment_content>
          <.attachment_title>{"quote-march.xlsx"}</.attachment_title>
          <.attachment_description>{dgettext("examples", "Uploading, 64%")}</.attachment_description>
        </.attachment_content>
        <.attachment_actions>
          <.attachment_action label={dgettext("examples", "Cancel the upload")}>
            <.icon name="x" />
          </.attachment_action>
        </.attachment_actions>
      </.attachment>
    </div>
    """
  end
end
