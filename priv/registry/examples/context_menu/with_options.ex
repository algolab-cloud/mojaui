defmodule MojaUI.Examples.ContextMenu.WithOptions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ContextMenu
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Checkbox items, radio items and a sub-menu")

  def description,
    do: dgettext("examples", "Checkbox and radio items that the server keeps.")

  def mount(socket),
    do: {:ok, assign(socket, tick: 0, bookmarks: true, urls: false, person: "amina", chosen: nil)}

  def handle_event("toggle", %{"item" => "bookmarks", "checked" => checked}, socket),
    do: {:noreply, assign(socket, :bookmarks, checked)}

  def handle_event("toggle", %{"item" => "urls", "checked" => checked}, socket),
    do: {:noreply, assign(socket, :urls, checked)}

  def handle_event("person", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :person, value)}

  def handle_event("choose", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :chosen, value)}

  # The server changes the state itself: no change event comes back.
  def handle_event("reset", _params, socket),
    do: {:noreply, assign(socket, bookmarks: false, urls: true, person: "juma")}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4">
      <.context_menu
        id="options-menu"
        {context_menu_state(checked: %{"bookmarks" => @bookmarks, "urls" => @urls}, values: %{"person" => @person})}
      >
        <.context_menu_trigger
          id="options-menu-area"
          class="flex h-[150px] w-[300px] items-center justify-center rounded-md border border-dashed text-sm"
        >
          {dgettext("examples", "Right click here")}
        </.context_menu_trigger>
        <.context_menu_content class="w-64">
          <.context_menu_sub>
            <.context_menu_sub_trigger inset>
              {dgettext("examples", "More Tools")}
            </.context_menu_sub_trigger>
            <.context_menu_sub_content class="w-48">
              <.context_menu_item on_select="choose" value="save_page" target={@myself}>
                {dgettext("examples", "Save Page...")}
              </.context_menu_item>
              <.context_menu_item on_select="choose" value="shortcut" target={@myself}>
                {dgettext("examples", "Create Shortcut...")}
              </.context_menu_item>
              <.context_menu_separator />
              <.context_menu_item
                variant="destructive"
                on_select="choose"
                value="delete"
                target={@myself}
              >
                {dgettext("examples", "Delete")}
              </.context_menu_item>
            </.context_menu_sub_content>
          </.context_menu_sub>
          <.context_menu_separator />
          <.context_menu_checkbox_item
            value="bookmarks"
            checked={@bookmarks}
            on_change="toggle"
            target={@myself}
          >
            {dgettext("examples", "Show Bookmarks")}
          </.context_menu_checkbox_item>
          <.context_menu_checkbox_item
            value="urls"
            checked={@urls}
            on_change="toggle"
            target={@myself}
          >
            {dgettext("examples", "Show Full URLs")}
          </.context_menu_checkbox_item>
          <.context_menu_separator />
          <.context_menu_label inset>{dgettext("examples", "People")}</.context_menu_label>
          <.context_menu_radio_group
            name="person"
            value={@person}
            on_change="person"
            target={@myself}
          >
            <.context_menu_radio_item value="amina">{"Amina Hassan"}</.context_menu_radio_item>
            <.context_menu_radio_item value="juma">{"Juma Mwita"}</.context_menu_radio_item>
          </.context_menu_radio_group>
        </.context_menu_content>
      </.context_menu>
      <.button
        id="options-reset"
        variant="outline"
        size="sm"
        phx-click="reset"
        phx-target={@myself}
      >
        {dgettext("examples", "Reset the options")}
      </.button>
      <p id="options-menu-state" class="text-sm text-muted-foreground">
        {dgettext("examples", "Bookmarks: %{bookmarks}, full URLs: %{urls}, person: %{person}",
          bookmarks: to_string(@bookmarks),
          urls: to_string(@urls),
          person: @person
        )}
      </p>
      <p id="options-menu-chosen" class="text-sm text-muted-foreground">
        {if @chosen, do: dgettext("examples", "Chosen: %{value}", value: @chosen)}
      </p>
    </div>
    """
  end
end
