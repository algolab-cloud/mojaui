defmodule MojaUI.Examples.Tool.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "Every state")

  def description,
    do:
      dgettext(
        "examples",
        "The icon says what kind of call it is. How it stands is in the words, so say it in the title."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace label={dgettext("examples", "Tool calls")}>
        <.trace_step
          icon="search"
          title={dgettext("examples", "Searched the orders")}
          duration="0.8 s"
        />
        <.trace_step
          icon="globe"
          title={dgettext("examples", "Could not open the page")}
          status="error"
        />
        <.trace_step
          icon="mail"
          title={dgettext("examples", "Refused: send an e-mail")}
          status="skipped"
        />
        <.trace_step
          icon="file-text"
          title={dgettext("examples", "Reading the contract")}
          status="running"
        />
        <.trace_step title={dgettext("examples", "Waits for your answer")} status="pending" />
      </.trace>
    </div>
    """
  end
end
