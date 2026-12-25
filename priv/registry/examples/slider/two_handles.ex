defmodule MojaUI.Examples.Slider.TwoHandles do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Slider

  @impl true
  def title, do: dgettext("examples", "Two handles")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "A list of two numbers gives a range. The form sends both, lowest first."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{"price" => ["20", "65"]}, as: "filter") end)}
  end

  @impl true
  def handle_event("change", %{"filter" => params}, socket) do
    {:noreply, assign(socket, :form, to_form(params, as: "filter"))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form for={@form} id={"#{@id}-form"} phx-change="change" phx-target={@myself}>
        <.field
          :let={c}
          field={@form[:price]}
          id={"#{@id}-price"}
          label={dgettext("examples", "Price")}
          description={
            dgettext("examples", "From %{low} to %{high} thousand shillings.",
              low: Enum.at(@form[:price].value, 0),
              high: Enum.at(@form[:price].value, 1)
            )
          }
        >
          <.slider {c} step={5} min_distance={10} />
        </.field>
      </.form>
    </div>
    """
  end
end
