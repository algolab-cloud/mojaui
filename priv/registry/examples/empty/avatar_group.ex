defmodule MojaUI.Examples.Empty.AvatarGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Avatar
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "With an avatar group")

  def description,
    do: dgettext("examples", "An invitation to fill an empty team.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.empty>
        <.empty_header>
          <.empty_media>
            <.avatar_group>
              <.avatar>
                <.avatar_fallback>{"AJ"}</.avatar_fallback>
              </.avatar>
              <.avatar>
                <.avatar_fallback>{"BM"}</.avatar_fallback>
              </.avatar>
              <.avatar>
                <.avatar_fallback>{"NK"}</.avatar_fallback>
              </.avatar>
            </.avatar_group>
          </.empty_media>
          <.empty_title>{dgettext("examples", "No one in this team")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "Invite your colleagues to answer calls with you.")}
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <.button size="sm"><.icon name="plus" />{dgettext("examples", "Invite")}</.button>
        </.empty_content>
      </.empty>
    </div>
    """
  end
end
