defmodule MojaUI.Examples.TagsInput.Suggestions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.TagsInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Suggestions from the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server suggests as you type.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, typed: "")}

  @impl true
  def handle_event("search", %{"q" => query}, socket) do
    {:noreply, assign(socket, :typed, query)}
  end

  defp suggestions(query) do
    [
      dgettext("examples", "Maize"),
      dgettext("examples", "Rice"),
      dgettext("examples", "Beans"),
      dgettext("examples", "Cassava"),
      dgettext("examples", "Bananas")
    ]
    |> Enum.filter(&String.contains?(String.downcase(&1), String.downcase(query)))
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-2">
      <.label for={"#{@id}-crops"}>{dgettext("examples", "Crops")}</.label>
      <.tags_input
        id={"#{@id}-crops"}
        name="crops"
        suggestions={suggestions(@typed)}
        on_search="search"
        target={@myself}
      />
    </div>
    """
  end
end
