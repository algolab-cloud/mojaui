defmodule MojaUI.Examples.CopyButton.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CopyButton

  def title, do: dgettext("examples", "Copy a text")

  def description,
    do: dgettext("examples", "The icon turns into a tick for two seconds.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm justify-items-start gap-4">
      <div class="flex w-full items-center gap-2 rounded-md border py-1 ps-3 pe-1 text-sm">
        <span id={"#{@id}-number"} class="min-w-0 flex-1 truncate tabular-nums">0712 345 678</span>
        <.copy_button
          id={"#{@id}-copy"}
          value="0712 345 678"
          label={dgettext("examples", "Copy the number")}
        />
      </div>
      <.copy_button
        id={"#{@id}-link"}
        value="https://example.com/orders/1042"
        label={dgettext("examples", "Copy link")}
        variant="outline"
        show_label
      />
    </div>
    """
  end
end
