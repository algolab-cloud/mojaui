defmodule MojaUI.Examples.Item.Image do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Image")

  def description,
    do: dgettext("examples", "A square picture, for a product or a file preview.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:art, fn ->
       "data:image/svg+xml," <>
         URI.encode(
           ~s(<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="slategray"/><circle cx="14" cy="14" r="6" fill="gainsboro"/><path d="M0 40l16-16 8 8 6-6 10 10v4z" fill="lightsteelblue"/></svg>)
         )
     end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.item_group role="list">
        <div
          :for={
            {name, note, price} <- [
              {dgettext("examples", "Ceramic mug"), dgettext("examples", "In stock: 24"),
               "TZS 12,000"},
              {dgettext("examples", "Cotton tote"), dgettext("examples", "In stock: 8"), "TZS 18,500"}
            ]
          }
          role="listitem"
        >
          <.item>
            <.item_media variant="image"><img src={@art} alt="" /></.item_media>
            <.item_content>
              <.item_title>{name}</.item_title>
              <.item_description>{note}</.item_description>
            </.item_content>
            <.item_content>
              <.item_description>{price}</.item_description>
            </.item_content>
          </.item>
        </div>
      </.item_group>
    </div>
    """
  end
end
