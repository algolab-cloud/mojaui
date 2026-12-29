defmodule MojaUI.Examples.SignaturePad.Png do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignaturePad

  @impl true
  def title, do: dgettext("examples", "As a picture")

  @impl true
  def description,
    do: dgettext("examples", "The server gets a PNG with a clear ground, black on white paper.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, value: "")}

  @impl true
  def handle_event("change", %{"receipt" => value}, socket),
    do: {:noreply, assign(socket, value: if(valid?(value), do: value, else: ""))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4">
      <form id={"#{@id}-form"} phx-change="change" phx-target={@myself}>
        <.signature_pad
          id="receipt"
          name="receipt"
          value={@value}
          format="png"
          typed={false}
          label={dgettext("examples", "Signature of the receiver")}
        />
      </form>
      <p id={"#{@id}-size"} class="text-sm text-muted-foreground tabular-nums">
        <%= if @value == "" do %>
          {dgettext("examples", "No picture yet.")}
        <% else %>
          {dgettext("examples", "PNG of %{size} kB",
            size: Float.round(byte_size(@value) * 0.75 / 1000, 1)
          )}
        <% end %>
      </p>
    </div>
    """
  end
end
