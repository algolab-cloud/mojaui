defmodule MojaUI.Examples.Breadcrumb.Separator do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb

  @impl true
  def title, do: dgettext("examples", "Custom separator")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.breadcrumb>
        <.breadcrumb_list>
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Home")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator>
            <.slash />
          </.breadcrumb_separator>
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Components")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator>
            <.slash />
          </.breadcrumb_separator>
          <.breadcrumb_item>
            <.breadcrumb_page>{dgettext("examples", "Breadcrumb")}</.breadcrumb_page>
          </.breadcrumb_item>
        </.breadcrumb_list>
      </.breadcrumb>
    </div>
    """
  end

  # Lucide's `slash` (lucide-static 1.94.0, ISC). The `icon` component does not
  # carry it yet, so the example draws the same path itself.
  defp slash(assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
      class="size-4 shrink-0 rtl:-scale-x-100"
      aria-hidden="true"
    >
      <path d="M22 2 2 22" />
    </svg>
    """
  end
end
