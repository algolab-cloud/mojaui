defmodule MojaUI.Examples.Reasoning.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Collapsible
  import MojaUI.Components.Icon
  import MojaUI.Components.Marker, only: [marker_content: 1]

  def title, do: dgettext("examples", "Open while it thinks")

  def description,
    do:
      dgettext(
        "examples",
        "The server opens it while the text comes and folds it when the answer starts. A press opens it again."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, text: thought(), thinking: false, open: true)}

  @impl true
  def update(%{words: []}, socket), do: {:ok, assign(socket, thinking: false, open: false)}

  def update(%{words: [word | rest]}, socket) do
    send_update_after(socket.assigns.myself, [words: rest], 70)
    {:ok, assign(socket, text: socket.assigns.text <> word <> " ")}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("think", _params, %{assigns: %{thinking: false}} = socket) do
    send_update_after(socket.assigns.myself, [words: String.split(thought(), " ")], 200)
    {:noreply, assign(socket, text: "", thinking: true, open: true)}
  end

  def handle_event("think", _params, socket), do: {:noreply, socket}

  def handle_event("open", %{"open" => open}, socket),
    do: {:noreply, assign(socket, open: open == "true")}

  defp thought do
    dgettext(
      "examples",
      "The bus leaves at 06:30 and needs four hours. The meeting starts at 11:00, so there is half an hour to spare.\n\nThe road floods in April. Then the ride took six hours last year, which is too late. The bus of the evening before is safer."
    )
  end

  defp paragraphs(text), do: text |> String.split("\n\n") |> Enum.with_index()

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex min-h-80 w-full max-w-md flex-col gap-4 text-sm leading-relaxed">
      <.collapsible
        :let={trigger}
        id={"#{@id}-thought"}
        open={@open}
        on_open_change="open"
        target={@myself}
      >
        <.collapsible_trigger
          {trigger}
          class="flex w-fit items-center gap-2 rounded-md text-muted-foreground transition-colors hover:text-foreground"
        >
          <.icon
            name={if @thinking, do: "loader-circle", else: "circle-check"}
            class={@thinking && "animate-spin motion-reduce:animate-none"}
          />
          <.marker_content shimmer={@thinking}>
            {if @thinking,
              do: dgettext("examples", "Thinking…"),
              else: dgettext("examples", "Thought for 4 seconds")}
          </.marker_content>
          <.icon
            name="chevron-right"
            class="-ms-1 transition-transform in-[[open]>summary]:rotate-90 motion-reduce:transition-none rtl:-scale-x-100"
          />
        </.collapsible_trigger>
        <.collapsible_content class="ms-2 mt-2 space-y-3 border-s ps-4 text-muted-foreground">
          <p :for={{text, i} <- paragraphs(@text)} :key={i}>{text}</p>
        </.collapsible_content>
      </.collapsible>
      <p :if={!@thinking}>
        {dgettext(
          "examples",
          "Take the evening bus on the 13th. In April the morning one may come too late."
        )}
      </p>
      <.button
        variant="outline"
        size="sm"
        class="mt-auto self-start"
        phx-click="think"
        phx-target={@myself}
      >
        {dgettext("examples", "Play again")}
      </.button>
    </div>
    """
  end
end
