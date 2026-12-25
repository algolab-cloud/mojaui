defmodule MojaUI.Examples.Sheet.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sheet
  import MojaUI.Components.Button
  import MojaUI.Components.Input
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Edit profile")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A panel that slides in to edit something without leaving the page.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.sheet id="sheet-basic">
        <.sheet_trigger for="sheet-basic" variant="outline">
          {dgettext("examples", "Open")}
        </.sheet_trigger>
        <.sheet_content for="sheet-basic">
          <.sheet_header>
            <.sheet_title for="sheet-basic">{dgettext("examples", "Edit profile")}</.sheet_title>
            <.sheet_description for="sheet-basic">
              {dgettext("examples", "Make changes to your profile here. Click save when you're done.")}
            </.sheet_description>
          </.sheet_header>
          <div class="grid flex-1 auto-rows-min gap-6 px-4">
            <div class="grid gap-3">
              <.label for="sheet-basic-name">{dgettext("examples", "Name")}</.label>
              <.input
                id="sheet-basic-name"
                name="name"
                placeholder={dgettext("examples", "Your name")}
              />
            </div>
            <div class="grid gap-3">
              <.label for="sheet-basic-username">{dgettext("examples", "Username")}</.label>
              <.input
                id="sheet-basic-username"
                name="username"
                placeholder={dgettext("examples", "Your username")}
              />
            </div>
          </div>
          <.sheet_footer>
            <.button type="submit">{dgettext("examples", "Save changes")}</.button>
            <.sheet_close for="sheet-basic">
              <.button variant="outline" class="w-full">{dgettext("examples", "Close")}</.button>
            </.sheet_close>
          </.sheet_footer>
        </.sheet_content>
      </.sheet>
    </div>
    """
  end
end
