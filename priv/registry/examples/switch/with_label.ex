defmodule MojaUI.Examples.Switch.WithLabel do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "With a label")

  def description,
    do: dgettext("examples", "A switch and the words that name it.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="flex items-center gap-3">
        <.switch id={"#{@id}-airplane"} name="airplane" />
        <.label for={"#{@id}-airplane"}>{dgettext("examples", "Airplane mode")}</.label>
      </div>

      <div class="flex items-center justify-between gap-4 rounded-lg border p-4">
        <div class="grid gap-1.5">
          <.label for={"#{@id}-emails"}>{dgettext("examples", "Marketing emails")}</.label>
          <p id={"#{@id}-emails-description"} class="text-sm text-muted-foreground">
            {dgettext("examples", "Receive news about new features.")}
          </p>
        </div>
        <.switch
          id={"#{@id}-emails"}
          name="emails"
          checked
          aria-describedby={"#{@id}-emails-description"}
        />
      </div>
    </div>
    """
  end
end
