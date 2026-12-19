defmodule MojaUIDocsWeb.HomeLive do
  @moduledoc """
  Placeholder home page of the docs site. The real site arrives in M1-13.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :page_title, "MojaUI")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main id="home" class="mx-auto max-w-2xl px-4 py-16">
      <h1 class="text-2xl font-semibold">MojaUI</h1>
      <p class="mt-2">{dgettext("docs", "Pre-alpha, not ready for use.")}</p>
    </main>
    """
  end
end
