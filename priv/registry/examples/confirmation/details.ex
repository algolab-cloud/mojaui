defmodule MojaUI.Examples.Confirmation.Details do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Checkbox
  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Icon
  import MojaUI.Components.Item
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "With what will run")

  def description,
    do:
      dgettext(
        "examples",
        "Show the exact command, not a summary of it. The choice to stop asking is for this conversation only."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, said: nil)}

  @impl true
  def handle_event("answer", %{"answer" => "yes"} = params, socket) do
    said =
      if params["always"] == "true",
        do: dgettext("examples", "Allowed, and it will not ask again here."),
        else: dgettext("examples", "Allowed this once.")

    {:noreply, assign(socket, said: said)}
  end

  def handle_event("answer", _params, socket),
    do: {:noreply, assign(socket, said: dgettext("examples", "Refused. Nothing ran."))}

  @impl true
  def render(assigns) do
    ~H"""
    <form id={@id} phx-submit="answer" phx-target={@myself} class="w-full max-w-lg space-y-3">
      <.item variant="outline" size="sm" role="group" aria-labelledby={"#{@id}-what"}>
        <.item_media variant="icon"><.icon name="terminal" /></.item_media>
        <.item_content>
          <.item_title id={"#{@id}-what"}>
            {dgettext("examples", "Run this command?")}
          </.item_title>
          <.item_description>
            {dgettext("examples", "It removes the old exports, 214 files.")}
          </.item_description>
        </.item_content>
        <.item_footer class="flex-col items-stretch gap-3">
          <.code_block
            id={"#{@id}-command"}
            code="rm -r exports/2024"
            language="bash"
            highlight={&MojaUIDocs.Highlight.lines/2}
            copy={false}
          />
          <div class="flex flex-wrap items-center gap-2">
            <.checkbox id={"#{@id}-always"} name="always" />
            <.label for={"#{@id}-always"} class="me-auto font-normal">
              {dgettext("examples", "Do not ask again for this command")}
            </.label>
            <div class="ms-auto flex gap-2">
              <.button type="submit" name="answer" value="no" variant="outline" size="sm">
                {dgettext("examples", "Refuse")}
              </.button>
              <.button type="submit" name="answer" value="yes" variant="destructive" size="sm">
                {dgettext("examples", "Run it")}
              </.button>
            </div>
          </div>
        </.item_footer>
      </.item>
      <p role="status" class="min-h-5 text-sm text-muted-foreground">{@said}</p>
    </form>
    """
  end
end
