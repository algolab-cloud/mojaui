defmodule MojaUI.Examples.Message.Avatar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.Bubble
  import MojaUI.Components.Message

  def title, do: dgettext("examples", "Avatar")

  def description,
    do: dgettext("examples", "The avatar sits at the bottom of the message, at its own side.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-6">
      <.message>
        <.message_avatar>
          <.avatar>
            <.avatar_fallback>{"CU"}</.avatar_fallback>
          </.avatar>
        </.message_avatar>
        <.message_content>
          <.bubble variant="muted">
            <.bubble_content>{dgettext("examples", "Is the shop open on Sunday?")}</.bubble_content>
          </.bubble>
        </.message_content>
      </.message>
      <.message align="end">
        <.message_avatar>
          <.avatar>
            <.avatar_fallback>{"FD"}</.avatar_fallback>
          </.avatar>
        </.message_avatar>
        <.message_content>
          <.bubble>
            <.bubble_content>{dgettext("examples", "Yes, from 10:00 to 16:00.")}</.bubble_content>
          </.bubble>
        </.message_content>
      </.message>
    </div>
    """
  end
end
