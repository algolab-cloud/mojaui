defmodule MojaUI.Examples.Message.Transcript do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Message
  import MojaUI.Components.Bubble
  import MojaUI.Components.Marker
  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "A call transcript")

  def description,
    do: dgettext("examples", "The written record of a call, one turn after another.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-8 p-6">
      <.marker variant="border">
        <.marker_content>
          {dgettext("examples", "Call recording · 12 minutes")}
        </.marker_content>
      </.marker>
      <.message>
        <.message_avatar>
          <.avatar>
            <.avatar_fallback>{"AJ"}</.avatar_fallback>
          </.avatar>
        </.message_avatar>
        <.message_content>
          <.message_header>
            {dgettext("examples", "%{name} · %{time}", name: "Amina Juma", time: "00:04")}
          </.message_header>
          <.bubble variant="ghost">
            <.bubble_content>
              {dgettext(
                "examples",
                "Thanks for making the time. I wanted to walk through the rollout plan and check we're still aiming for next Friday."
              )}
            </.bubble_content>
          </.bubble>
        </.message_content>
      </.message>
      <.message>
        <.message_avatar>
          <.avatar>
            <.avatar_fallback>{"BM"}</.avatar_fallback>
          </.avatar>
        </.message_avatar>
        <.message_content>
          <.message_header>
            {dgettext("examples", "%{name} · %{time}", name: "Baraka Mushi", time: "00:31")}
          </.message_header>
          <.bubble variant="ghost">
            <.bubble_content>
              {dgettext(
                "examples",
                "We are. The only open item is the import check — I expect it to land today, then we freeze."
              )}
            </.bubble_content>
          </.bubble>
        </.message_content>
      </.message>
      <.marker variant="separator">
        <.marker_content>{dgettext("examples", "Highlight")}</.marker_content>
      </.marker>
      <.message>
        <.message_avatar>
          <.avatar>
            <.avatar_fallback>{"AJ"}</.avatar_fallback>
          </.avatar>
        </.message_avatar>
        <.message_content>
          <.message_header>
            {dgettext("examples", "%{name} · %{time}", name: "Amina Juma", time: "11:58")}
          </.message_header>
          <.bubble variant="ghost">
            <.bubble_content>
              {dgettext(
                "examples",
                "Great. I'll share the transcript and the action list after the call."
              )}
            </.bubble_content>
          </.bubble>
          <.message_footer>{dgettext("examples", "End of transcript")}</.message_footer>
        </.message_content>
      </.message>
    </div>
    """
  end
end
