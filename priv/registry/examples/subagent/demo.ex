defmodule MojaUI.Examples.Subagent.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "A helper and its work")

  def description,
    do:
      dgettext("examples", "The steps of the helper are inside its own step, with what it found.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace>
        <.trace_step
          id={"#{@id}-helper"}
          icon="bot"
          title={dgettext("examples", "The stock helper finished")}
          duration="48 s"
          open
        >
          <.trace>
            <.trace_step title={dgettext("examples", "Counted the boxes in the store room")} />
            <.trace_step title={dgettext("examples", "Compared them with the orders")} />
          </.trace>
          <p class="mt-3 text-foreground">
            {dgettext(
              "examples",
              "Six boxes of soap are missing. They were sold on Friday and not written down."
            )}
          </p>
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
