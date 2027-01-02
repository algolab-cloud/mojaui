defmodule MojaUI.Examples.EmojiPicker.Custom do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EmojiPicker

  def title, do: dgettext("examples", "Your own pictures")

  def description,
    do:
      dgettext(
        "examples",
        "`custom` adds pictures of yours in a group at the front. They are searched as the others."
      )

  def mount(socket), do: {:ok, assign(socket, :chosen, nil)}

  def handle_event("chosen", params, socket),
    do: {:noreply, assign(socket, :chosen, params["custom"] || params["emoji"])}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col items-center gap-4">
      <.emoji_picker
        id={"#{@id}-picker"}
        on_select="chosen"
        target={@myself}
        recent={0}
        custom_label={dgettext("examples", "Our team")}
        custom={[
          %{
            id: "logo",
            label: dgettext("examples", "Our logo"),
            src: "/images/logo.svg",
            words: ["mark"]
          },
          %{id: "balloon", label: dgettext("examples", "Day out"), src: "/images/photo.webp"}
        ]}
      />
      <p class="h-5 text-sm text-muted-foreground">{@chosen}</p>
    </div>
    """
  end
end
