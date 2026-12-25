defmodule MojaUI.Examples.Spinner.Empty do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Empty state")

  def description,
    do: dgettext("examples", "A whole area waiting for its first result.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.empty>
        <.empty_header>
          <.empty_media variant="icon"><.spinner /></.empty_media>
          <.empty_title>{dgettext("examples", "Preparing your report")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "This can take a minute. You can leave the page.")}
          </.empty_description>
        </.empty_header>
      </.empty>
    </div>
    """
  end
end
