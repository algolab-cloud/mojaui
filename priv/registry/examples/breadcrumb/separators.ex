defmodule MojaUI.Examples.Breadcrumb.Separators do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb

  def title, do: dgettext("examples", "Other marks")

  def description,
    do: dgettext("examples", "A slash, a dot or an arrow between the levels.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-4">
      <.breadcrumb
        :for={{variant, n} <- Enum.with_index(["slash", "dot", "arrow"], 1)}
        label={dgettext("examples", "Path %{n}", n: n)}
      >
        <.breadcrumb_list>
          <.breadcrumb_item>
            <.breadcrumb_link href="#home">{dgettext("examples", "Home")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator variant={variant} />
          <.breadcrumb_item>
            <.breadcrumb_link href="#reports">{dgettext("examples", "Reports")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator variant={variant} />
          <.breadcrumb_item>
            <.breadcrumb_page>{dgettext("examples", "Sales")}</.breadcrumb_page>
          </.breadcrumb_item>
        </.breadcrumb_list>
      </.breadcrumb>
    </div>
    """
  end
end
