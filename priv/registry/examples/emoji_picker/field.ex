defmodule MojaUI.Examples.EmojiPicker.Field do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.EmojiPicker
  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "A field of a form")

  def description,
    do:
      dgettext(
        "examples",
        "With `name` the emoji is sent with the form, and the button shows the one that is chosen."
      )

  def mount(socket), do: {:ok, assign(socket, icon: "🌱", name: "", saved: nil)}

  def handle_event("change", %{"icon" => icon, "name" => name}, socket),
    do: {:noreply, assign(socket, icon: icon, name: name)}

  def handle_event("save", %{"icon" => icon, "name" => name}, socket),
    do: {:noreply, assign(socket, :saved, "#{icon} #{name}")}

  def render(assigns) do
    ~H"""
    <form
      id={@id}
      phx-change="change"
      phx-submit="save"
      phx-target={@myself}
      class="grid w-full max-w-sm gap-3"
    >
      <.label for={"#{@id}-name"}>{dgettext("examples", "Name of the project")}</.label>
      <div class="flex gap-2">
        <.emoji_button
          id={"#{@id}-icon"}
          label={dgettext("examples", "Icon of the project")}
          name="icon"
          value={@icon}
          variant="outline"
        />
        <.input id={"#{@id}-name"} name="name" value={@name} />
        <.button type="submit">{dgettext("examples", "Save")}</.button>
      </div>
      <p :if={@saved} role="status" class="text-sm text-muted-foreground">{@saved}</p>
    </form>
    """
  end
end
