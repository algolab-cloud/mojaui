defmodule MojaUI.Examples.Sonner.Flash do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  # A live component's flash reaches the page's `@flash` only with a
  # navigation (LiveView copies it into the next page), so every button here
  # navigates: to this page again, or to the next one. In a LiveView,
  # `put_flash/3` alone is enough. The page passes the two paths, `this_page`
  # (its own) and `next_page`.
  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "From the flash")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "LiveView flash messages shown as toasts.")

  @impl true
  def handle_event("flash", %{"kind" => kind}, socket) when kind in ~w(info success error) do
    {:noreply,
     socket |> put_flash(kind, message(kind)) |> push_navigate(to: socket.assigns.this_page)}
  end

  def handle_event("save-and-continue", _params, socket) do
    {:noreply,
     socket
     |> put_flash(:success, dgettext("examples", "Saved. This is the next page."))
     |> push_navigate(to: socket.assigns.next_page)}
  end

  def handle_event("continue", _params, socket),
    do: {:noreply, push_navigate(socket, to: socket.assigns.next_page)}

  defp message("info"), do: dgettext("examples", "Your profile was updated.")
  defp message("success"), do: dgettext("examples", "The invoice was sent.")
  defp message("error"), do: dgettext("examples", "The payment failed.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-2">
      <.button
        :for={
          {kind, label} <- [
            {"info", dgettext("examples", "Info")},
            {"success", dgettext("examples", "Success")},
            {"error", dgettext("examples", "Error")}
          ]
        }
        id={"sonner-flash-" <> kind}
        variant="outline"
        phx-click="flash"
        phx-value-kind={kind}
        phx-target={@myself}
      >
        {label}
      </.button>
      <.button id="sonner-flash-save" phx-click="save-and-continue" phx-target={@myself}>
        {dgettext("examples", "Save and continue")}
      </.button>
      <.button id="sonner-flash-continue" variant="ghost" phx-click="continue" phx-target={@myself}>
        {dgettext("examples", "Continue without saving")}
      </.button>
    </div>
    """
  end
end
