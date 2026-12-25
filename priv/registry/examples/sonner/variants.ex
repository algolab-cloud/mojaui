defmodule MojaUI.Examples.Sonner.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Variants")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Default, success, info, warning and error.")

  @impl true
  def handle_event("show", %{"variant" => variant}, socket) do
    {:noreply, MojaUI.Toast.push(socket, text(variant), variant: variant)}
  end

  defp text("default"), do: dgettext("examples", "Event has been created")
  defp text("success"), do: dgettext("examples", "Event has been created")
  defp text("info"), do: dgettext("examples", "Be at the area 10 minutes before the event time")
  defp text("warning"), do: dgettext("examples", "Event start time cannot be earlier than 8am")
  defp text("error"), do: dgettext("examples", "Event has not been created")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-2">
      <.button
        :for={
          {variant, label} <- [
            {"default", dgettext("examples", "Default")},
            {"success", dgettext("examples", "Success")},
            {"info", dgettext("examples", "Info")},
            {"warning", dgettext("examples", "Warning")},
            {"error", dgettext("examples", "Error")}
          ]
        }
        id={"sonner-variant-" <> variant}
        variant="outline"
        phx-click="show"
        phx-value-variant={variant}
        phx-target={@myself}
      >
        {label}
      </.button>
    </div>
    """
  end
end
