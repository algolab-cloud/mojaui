defmodule MojaUI.Examples.EmojiPicker.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EmojiPicker

  def title, do: dgettext("examples", "Small, large and short")

  def description,
    do:
      dgettext(
        "examples",
        "`size`, `columns`, `tabs` and `groups` say how it looks, and `emojis` keeps only a few."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-start justify-center gap-6">
      <.emoji_picker
        id={"#{@id}-small"}
        label={dgettext("examples", "Small")}
        size="sm"
        columns={7}
        tabs="bottom"
        groups={~w(nature food travel)}
        recent={0}
        tones={false}
        preview={false}
        grid_class="h-48"
      />
      <.emoji_picker
        id={"#{@id}-large"}
        label={dgettext("examples", "Large")}
        size="lg"
        columns={6}
        tabs="none"
        recent={0}
        grid_class="h-56"
      />
      <.emoji_picker
        id={"#{@id}-few"}
        label={dgettext("examples", "How was it?")}
        emojis={~w(😍 🙂 😐 🙁 😡)}
        columns={5}
        size="lg"
        search={false}
        tones={false}
        preview={false}
        grid_class="h-auto"
      />
    </div>
    """
  end
end
