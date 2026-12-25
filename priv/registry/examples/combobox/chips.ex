defmodule MojaUI.Examples.Combobox.Chips do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "Choices as chips")

  def description,
    do:
      dgettext(
        "examples",
        "Each choice is a chip in the field. Backspace in the empty field removes the last one."
      )

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: ["swahili", "english"])}

  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value || [])}

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.field
        :let={c}
        id="chips-languages"
        name="languages"
        label={dgettext("examples", "Languages you speak")}
      >
        <.combobox
          {c}
          variant="input"
          multiple
          value={@value}
          on_change="changed"
          target={@myself}
          placeholder={dgettext("examples", "Add a language")}
          options={[
            {dgettext("examples", "Kiswahili"), "swahili"},
            {dgettext("examples", "English"), "english"},
            {dgettext("examples", "French"), "french"},
            {dgettext("examples", "Arabic"), "arabic"},
            {dgettext("examples", "Portuguese"), "portuguese"},
            {dgettext("examples", "Hindi"), "hindi"}
          ]}
        />
      </.field>
      <span id="chips-value" class="sr-only">{Enum.join(@value, ",")}</span>
    </div>
    """
  end
end
