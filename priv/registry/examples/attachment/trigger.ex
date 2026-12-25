defmodule MojaUI.Examples.Attachment.Trigger do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Whole card as a button")

  def description,
    do:
      dgettext(
        "examples",
        "attachment_trigger makes the whole file one control while its remove button stays separate."
      )

  def mount(socket), do: {:ok, assign(socket, tick: 0, opened: false)}

  def handle_event("open", _params, socket), do: {:noreply, assign(socket, :opened, true)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm flex-col gap-3 p-6">
      <.attachment class="w-full">
        <.attachment_media><.icon name="file-text" /></.attachment_media>
        <.attachment_content>
          <.attachment_title>{"contract.pdf"}</.attachment_title>
          <.attachment_description>{dgettext("examples", "Press to open")}</.attachment_description>
        </.attachment_content>
        <.attachment_actions>
          <.attachment_action label={dgettext("examples", "Remove contract.pdf")}>
            <.icon name="x" />
          </.attachment_action>
        </.attachment_actions>
        <.attachment_trigger
          label={dgettext("examples", "Open contract.pdf")}
          phx-click="open"
          phx-target={@myself}
        />
      </.attachment>
      <p role="status" class="text-sm text-muted-foreground">
        {if @opened,
          do: dgettext("examples", "The server opened the file."),
          else: dgettext("examples", "Nothing opened yet.")}
      </p>
    </div>
    """
  end
end
