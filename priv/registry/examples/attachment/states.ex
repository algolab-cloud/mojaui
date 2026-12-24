defmodule MojaUI.Examples.Attachment.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Icon
  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "States, sizes and orientation")

  def description,
    do:
      dgettext(
        "examples",
        "Every state of a file, the three sizes and the tile shape on one screen."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-xl flex-col gap-6 p-6">
      <div class="flex flex-col items-start gap-3">
        <.attachment state="idle">
          <.attachment_media><.icon name="plus" /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{dgettext("examples", "Add a file")}</.attachment_title>
            <.attachment_description>
              {dgettext("examples", "Drop it here")}
            </.attachment_description>
          </.attachment_content>
          <.attachment_trigger label={dgettext("examples", "Add a file")} />
        </.attachment>
        <.attachment state="uploading">
          <.attachment_media><.spinner /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{"budget-2027.pdf"}</.attachment_title>
            <.attachment_description>{"42%"}</.attachment_description>
          </.attachment_content>
        </.attachment>
        <.attachment state="processing">
          <.attachment_media><.spinner /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{"meeting-notes.txt"}</.attachment_title>
            <.attachment_description>
              {dgettext("examples", "Reading the file")}
            </.attachment_description>
          </.attachment_content>
        </.attachment>
        <.attachment state="error">
          <.attachment_media><.icon name="circle-alert" /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{"holiday.exe"}</.attachment_title>
            <.attachment_description>
              {dgettext("examples", "This kind of file is not allowed")}
            </.attachment_description>
          </.attachment_content>
          <.attachment_actions>
            <.attachment_action label={dgettext("examples", "Remove")}>
              <.icon name="x" />
            </.attachment_action>
          </.attachment_actions>
        </.attachment>
        <.attachment state="done">
          <.attachment_media><.icon name="scroll-text" /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{"contract.pdf"}</.attachment_title>
            <.attachment_description>{"1.2 MB"}</.attachment_description>
          </.attachment_content>
          <.attachment_trigger label={dgettext("examples", "Open contract.pdf")} />
        </.attachment>
      </div>

      <div class="flex flex-col items-start gap-3">
        <.attachment size="sm">
          <.attachment_media><.icon name="scroll-text" /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{dgettext("examples", "A small one")}</.attachment_title>
            <.attachment_description>{"96 KB"}</.attachment_description>
          </.attachment_content>
        </.attachment>
        <.attachment size="xs">
          <.attachment_media><.icon name="scroll-text" /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{dgettext("examples", "An extra small one")}</.attachment_title>
          </.attachment_content>
        </.attachment>
      </div>

      <.attachment_group>
        <.attachment :for={n <- 1..4} orientation="vertical">
          <.attachment_media><.icon name="scroll-text" /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{dgettext("examples", "Page %{n}", n: n)}{".pdf"}</.attachment_title>
            <.attachment_description>{"#{n * 120} KB"}</.attachment_description>
          </.attachment_content>
        </.attachment>
      </.attachment_group>
    </div>
    """
  end
end
