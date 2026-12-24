defmodule MojaUI.Examples.Attachment.Group do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Group")

  def description,
    do:
      dgettext(
        "examples",
        "A row that scrolls sideways and takes keyboard focus, for many files."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.attachment_group aria-label={dgettext("examples", "Monthly reports")}>
        <.attachment :for={n <- 1..6} size="sm" class="w-52 shrink-0">
          <.attachment_media><.icon name="file-text" /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{dgettext("examples", "Report %{n}", n: n)}{".pdf"}</.attachment_title>
            <.attachment_description>{n * 140}{" KB"}</.attachment_description>
          </.attachment_content>
        </.attachment>
      </.attachment_group>
    </div>
    """
  end
end
