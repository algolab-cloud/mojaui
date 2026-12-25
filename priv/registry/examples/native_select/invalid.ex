defmodule MojaUI.Examples.NativeSelect.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.NativeSelect

  def title, do: dgettext("examples", "Invalid")

  def description,
    do: dgettext("examples", "A missing choice shows the danger border and says what to pick.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:errors, fn -> [dgettext("examples", "Choose a town.")] end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs">
      <.field :let={c} id={"#{@id}-town"} label={dgettext("examples", "Town")} errors={@errors}>
        <.native_select
          {c}
          name="town"
          prompt={dgettext("examples", "Choose a town")}
          options={["Arusha", "Dodoma", "Mbeya", "Mwanza"]}
        />
      </.field>
    </div>
    """
  end
end
