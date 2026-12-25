defmodule MojaUI.Examples.Switch.Description do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "With a description")

  def description,
    do: dgettext("examples", "A settings row: what it does on one side, the switch on the other.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm items-start justify-between gap-4">
      <div class="grid gap-1">
        <.label for={"#{@id}-sms"}>{dgettext("examples", "Text message alerts")}</.label>
        <p id={"#{@id}-help"} class="text-sm text-muted-foreground">
          {dgettext("examples", "We tell you when a call is missed.")}
        </p>
      </div>
      <.switch id={"#{@id}-sms"} name="sms" checked aria-describedby={"#{@id}-help"} />
    </div>
    """
  end
end
