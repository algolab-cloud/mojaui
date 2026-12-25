defmodule MojaUI.Examples.InputGroup.Addons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Icons, text and buttons")

  def description,
    do: dgettext("examples", "Addons on the sides and on their own rows.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.input_group>
        <.input_group_input
          id={"#{@id}-link"}
          readonly
          value="https://example.com/join"
          aria-label={dgettext("examples", "Invite link")}
        />
        <.input_group_addon align="inline-end">
          <.input_group_button size="icon-xs" label={dgettext("examples", "Copy the link")}>
            <.icon name="copy" />
          </.input_group_button>
        </.input_group_addon>
      </.input_group>

      <.input_group>
        <.input_group_addon>
          <.icon name="info" />
        </.input_group_addon>
        <.input_group_input
          id={"#{@id}-code"}
          aria-label={dgettext("examples", "Code")}
          placeholder={dgettext("examples", "Code")}
        />
        <.input_group_addon align="inline-end">
          <.input_group_button variant="secondary">
            {dgettext("examples", "Apply")}
          </.input_group_button>
        </.input_group_addon>
      </.input_group>

      <.input_group>
        <.input_group_textarea
          id={"#{@id}-message"}
          rows="3"
          aria-label={dgettext("examples", "Message")}
          placeholder={dgettext("examples", "Ask a question")}
        />
        <.input_group_addon align="block-end">
          <.input_group_text>{dgettext("examples", "0 of 200")}</.input_group_text>
          <.input_group_button variant="default" size="sm" class="ms-auto">
            {dgettext("examples", "Send")}
          </.input_group_button>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
