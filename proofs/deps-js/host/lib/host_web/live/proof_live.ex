defmodule HostWeb.ProofLive do
  @moduledoc """
  One page, three bundles (proof M0-02). The live action picks the script
  the root layout loads: `app.js` (`/`), `app_colocated.js` (`/colocated`) or
  the split ES module build (`/split`).
  """
  use HostWeb, :live_view

  import HostWeb.Widgets

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, bundle: socket.assigns.live_action, page_title: "deps-js")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Bundle">
      // A colocated hook in the default manifest. The generated app.js imports
      // `hooks` from "phoenix-colocated/host". LiveView writes that index.js
      // with a `hooks` export only when the app has no colocated code at all
      // or has at least one colocated hook: an app whose only colocated code
      // is plain ColocatedJS fails to bundle (see the decision record).
      export default {
        mounted() { this.el.dataset.hooked = "true" }
      }
    </script>
    <main class="p-8 space-y-6">
      <h1 id="bundle" phx-hook=".Bundle" data-bundle={@bundle} class="text-lg font-semibold">
        Bundle: {@bundle}
      </h1>
      <.select_demo id="role" />
      <.menu_demo id="actions" />
    </main>
    """
  end
end
