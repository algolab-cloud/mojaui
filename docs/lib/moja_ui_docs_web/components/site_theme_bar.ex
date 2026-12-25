defmodule MojaUIDocsWeb.SiteThemeBar do
  @moduledoc """
  The strip that shows while a theme is tried on the whole site: what is going on, a way to
  change it, and the way back. The builder says the same in its own panel, so the strip
  is not on that page.
  """
  use MojaUIDocsWeb, :html
  use Gettext, backend: MojaUIDocs.Gettext

  # The site is built with the registry's parts, not with the generated ones.
  import MojaUIDocsWeb.CoreComponents, only: []
  import MojaUI.Components.Button, only: [button: 1]

  attr :code, :string, required: true
  attr :path, :string, required: true

  def bar(assigns) do
    ~H"""
    <aside
      id="site-theme-bar"
      aria-label={dgettext("docs", "Theme on trial")}
      class="fixed inset-x-0 bottom-4 z-50 mx-auto flex w-fit max-w-[calc(100vw-2rem)] items-center gap-2 rounded-lg border bg-popover py-1.5 ps-4 pe-1.5 text-sm text-popover-foreground shadow-lg [body:has(#theme-builder)_&]:hidden"
    >
      <span class="truncate">{dgettext("docs", "You are trying a theme on this site.")}</span>
      <.button variant="ghost" size="sm" href={"/themes/" <> @code}>
        {dgettext("docs", "Change it")}
      </.button>
      <.stop path={@path} />
    </aside>
    """
  end

  attr :path, :string, default: "/"
  attr :rest, :global

  @doc "The button that gives the site its own look again."
  def stop(assigns) do
    ~H"""
    <%!-- The page may have changed without a request since this was written. --%>
    <.form
      for={%{}}
      action={~p"/theme/stop"}
      method="post"
      onsubmit="this.elements.to.value = location.pathname"
      {@rest}
    >
      <input type="hidden" name="to" value={@path} />
      <.button type="submit" size="sm">{dgettext("docs", "Back to normal")}</.button>
    </.form>
    """
  end
end
