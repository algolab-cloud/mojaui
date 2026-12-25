defmodule MojaUI.Examples.Rating.Submit do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Rating

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Sent on submit only")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The value is sent when the form is submitted.")

  # The form has no `phx-change`, so the server does not know the stars until it
  # is sent. The example route sends a tick every second, so browser tests can
  # check that a server patch leaves them alone.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, sent: nil)}

  @impl true
  def handle_event("send", %{"score" => score}, socket) do
    {:noreply, assign(socket, :sent, score)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <form
        id={"#{@id}-form"}
        phx-submit="send"
        phx-target={@myself}
        class="flex flex-col items-start gap-4"
      >
        <.rating
          id={"#{@id}-score"}
          name="score"
          value={nil}
          clearable
          label={dgettext("examples", "Your rating")}
        />
        <.button type="submit" size="sm" class="max-sm:h-10">{dgettext("examples", "Send")}</.button>
        <p :if={@sent} id={"#{@id}-sent"} role="status" class="text-sm text-muted-foreground">
          {dgettext("examples", "Sent:")} {@sent}
        </p>
        <span class="sr-only" id={"#{@id}-tick"}>{@tick}</span>
      </form>
    </div>
    """
  end
end
