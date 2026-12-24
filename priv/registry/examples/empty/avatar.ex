defmodule MojaUI.Examples.Empty.Avatar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Avatar
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "With an avatar")

  def description,
    do: dgettext("examples", "The person the screen is about.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.empty>
        <.empty_header>
          <.empty_media>
            <.avatar size="lg">
              <.avatar_fallback>{"NK"}</.avatar_fallback>
            </.avatar>
          </.empty_media>
          <.empty_title>{dgettext("examples", "Neema is offline")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "Leave a message and they will see it later.")}
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <.button size="sm">{dgettext("examples", "Leave a message")}</.button>
        </.empty_content>
      </.empty>
    </div>
    """
  end
end
