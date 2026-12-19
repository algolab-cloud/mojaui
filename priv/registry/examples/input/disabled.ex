defmodule MojaUI.Examples.Input.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Disabled")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.input
        id={"#{@id}-bare"}
        disabled
        aria-label={dgettext("examples", "Email")}
        placeholder={dgettext("examples", "Email")}
      />
      <div class="group grid gap-2" data-disabled="true">
        <.label for={"#{@id}-labelled"}>
          {dgettext("examples", "Email, dimmed with its input")}
        </.label>
        <.input
          id={"#{@id}-labelled"}
          disabled
          value={dgettext("examples", "name@example.com")}
        />
      </div>
    </div>
    """
  end
end
