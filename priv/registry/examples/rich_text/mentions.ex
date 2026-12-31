defmodule MojaUI.Examples.RichText.Mentions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RichText

  alias MojaUI.RichText

  @people [
    {"amina", "Amina Said"},
    {"baraka", "Baraka John"},
    {"chausiku", "Chausiku Ally"},
    {"daudi", "Daudi Peter"},
    {"eshe", "Eshe Omari"},
    {"faraji", "Faraji Musa"},
    {"goma", "Goma Hassan"},
    {"hadija", "Hadija Rajabu"}
  ]

  def title, do: dgettext("examples", "Mentions")

  def description,
    do: dgettext("examples", "Type @ and a name. The server looks for the people while you type.")

  def mount(socket), do: {:ok, assign(socket, people: [], told: [])}

  def handle_event("people", %{"query" => query}, socket) do
    query = String.downcase(query)

    found =
      for {id, name} <- @people, String.contains?(String.downcase(name), query) do
        %{id: id, label: name, description: role(id)}
      end

    {:noreply, assign(socket, :people, Enum.take(found, 5))}
  end

  def handle_event("change", %{"message" => message}, socket) do
    names = Map.new(@people)
    told = for id <- RichText.mentions(message), name = names[id], do: name
    {:noreply, assign(socket, :told, told)}
  end

  defp role(id) when id in ~w(amina daudi hadija), do: dgettext("examples", "Shop")
  defp role(_id), do: dgettext("examples", "Office")

  def render(assigns) do
    ~H"""
    <form id={@id} phx-change="change" phx-target={@myself} class="grid w-full max-w-lg gap-3">
      <.rich_text
        id={"#{@id}-message"}
        name="message"
        label={dgettext("examples", "Message")}
        placeholder={dgettext("examples", "Type @ to tell someone…")}
        tools={~w(bold italic | bullets tasks)}
        mentions={@people}
        on_mention="people"
        target={@myself}
        debounce="100"
      />
      <p id={"#{@id}-told"} role="status" class="text-sm text-muted-foreground">
        {if @told == [],
          do: dgettext("examples", "Nobody is told yet."),
          else: dgettext("examples", "Will be told: %{names}", names: Enum.join(@told, ", "))}
      </p>
    </form>
    """
  end
end
