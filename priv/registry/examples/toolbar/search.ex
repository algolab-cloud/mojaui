defmodule MojaUI.Examples.Toolbar.Search do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Toolbar

  def title, do: dgettext("examples", "Search only")

  def description,
    do: dgettext("examples", "A search box that filters the list the server draws.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:q, fn -> "" end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-3">
      <.toolbar
        for={to_form(%{}, as: :f)}
        id={"#{@id}-bar"}
        phx-change="filter"
        phx-target={@myself}
        active={@q != ""}
        on_clear="clear"
        target={@myself}
      >
        <.toolbar_search
          id={"#{@id}-q"}
          name="f[q]"
          value={@q}
          label={dgettext("examples", "Search towns")}
          placeholder={dgettext("examples", "Search towns")}
          on_clear="clear"
          target={@myself}
        />
      </.toolbar>
      <div role="status">
        <ul class="grid gap-1 text-sm">
          <li :for={
            town <-
              Enum.filter(
                ["Arusha", "Dodoma", "Mbeya", "Morogoro", "Mwanza", "Tanga"],
                &String.contains?(String.downcase(&1), String.downcase(@q))
              )
          }>
            {town}
          </li>
        </ul>
      </div>
    </div>
    """
  end

  @impl true
  def handle_event("filter", params, socket),
    do: {:noreply, assign(socket, :q, get_in(params, ["f", "q"]) || "")}

  def handle_event("clear", _params, socket), do: {:noreply, assign(socket, :q, "")}
end
