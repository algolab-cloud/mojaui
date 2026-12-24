defmodule MojaUI.Examples.Select.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Select

  def title, do: dgettext("examples", "Invalid")

  def description,
    do: dgettext("examples", "A missing choice gets the danger border and a message.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:errors, fn -> [dgettext("examples", "Choose a branch.")] end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs">
      <.field :let={c} id={"#{@id}-branch"} label={dgettext("examples", "Branch")} errors={@errors}>
        <.select
          {c}
          name="branch"
          label={dgettext("examples", "Branch")}
          placeholder={dgettext("examples", "Choose a branch")}
          options={["Kariakoo", "Mlimani", "Posta"]}
          class="w-full"
        />
      </.field>
    </div>
    """
  end
end
