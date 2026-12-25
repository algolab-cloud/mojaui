defmodule MojaUI.Examples.RadioGroup.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Invalid")

  def description,
    do: dgettext("examples", "The error is linked to the group and read out.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:errors, fn -> [dgettext("examples", "Choose how to pay.")] end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.field :let={c} id={"#{@id}-pay"} label={dgettext("examples", "Payment")} errors={@errors}>
        <.radio_group {c} aria-labelledby={"#{c.id}-label"}>
          <:item value="cash" label={dgettext("examples", "Cash on delivery")} />
          <:item value="mobile" label={dgettext("examples", "Mobile money")} />
        </.radio_group>
      </.field>
    </div>
    """
  end
end
