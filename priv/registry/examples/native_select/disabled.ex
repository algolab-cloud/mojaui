defmodule MojaUI.Examples.NativeSelect.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.NativeSelect

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "A disabled select.")

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :fruits, [
        {dgettext("examples", "Apple"), "apple"},
        {dgettext("examples", "Banana"), "banana"}
      ])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.native_select
        id={"#{@id}-bare"}
        disabled
        options={@fruits}
        aria-label={dgettext("examples", "Fruit")}
      />
      <div class="group grid gap-2" data-disabled="true">
        <.label for={"#{@id}-labelled"}>
          {dgettext("examples", "Fruit, dimmed with its select")}
        </.label>
        <.native_select id={"#{@id}-labelled"} disabled value="banana" options={@fruits} />
      </div>
    </div>
    """
  end
end
