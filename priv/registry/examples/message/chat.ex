defmodule MojaUI.Examples.Message.Chat do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Message
  import MojaUI.Components.Bubble
  import MojaUI.Components.Marker
  import MojaUI.Components.Avatar
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "A conversation")

  def description,
    do:
      dgettext(
        "examples",
        "A conversation with avatars, names, grouped replies and a typing status."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-8 p-6">
      <.marker variant="separator">
        <.marker_content>{dgettext("examples", "Today")}</.marker_content>
      </.marker>
      <.message>
        <.message_avatar>
          <.avatar>
            <.avatar_fallback>{"AJ"}</.avatar_fallback>
          </.avatar>
        </.message_avatar>
        <.message_content>
          <.message_header>
            {dgettext("examples", "%{name} · %{time}", name: "Amina Juma", time: "09:41")}
          </.message_header>
          <.bubble variant="muted">
            <.bubble_content>
              {dgettext("examples", "Morning! Did the notes from the call go out?")}
            </.bubble_content>
            <.bubble_reactions side="top" align="end">👍</.bubble_reactions>
          </.bubble>
        </.message_content>
      </.message>
      <.message_group>
        <.message align="end">
          <.message_content>
            <.bubble>
              <.bubble_content>
                {dgettext("examples", "Just now — check your inbox.")}
              </.bubble_content>
            </.bubble>
          </.message_content>
        </.message>
        <.message align="end">
          <.message_content>
            <.bubble>
              <.bubble_content>
                {dgettext("examples", "There's a section on the rollout.")}
              </.bubble_content>
            </.bubble>
            <.message_footer>{dgettext("examples", "Delivered · 09:44")}</.message_footer>
          </.message_content>
        </.message>
      </.message_group>
      <.marker role="status">
        <.marker_icon>
          <.icon name="loader-circle" class="animate-spin motion-reduce:animate-none" />
        </.marker_icon>
        <.marker_content>
          {dgettext("examples", "%{name} is typing", name: "Amina")}
        </.marker_content>
      </.marker>
    </div>
    """
  end
end
