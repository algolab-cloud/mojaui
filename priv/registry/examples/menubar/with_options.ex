defmodule MojaUI.Examples.Menubar.WithOptions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Menubar
  import MojaUI.Components.Button

  @impl true
  def title, do: dgettext("examples", "Checkbox items and radio items")

  @impl true
  def description,
    do: dgettext("examples", "Checkbox and radio items that the server keeps.")

  # The docs route ticks this example once a second, so the browser tests can
  # check that the menus, with their server-set state, stay open across patches.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket),
    do:
      {:ok, assign(socket, tick: 0, bookmarks: false, urls: true, profile: "benoit", changes: 0)}

  @impl true
  def handle_event("toggle", %{"item" => "bookmarks", "checked" => checked}, socket),
    do: {:noreply, assign(socket, bookmarks: checked, changes: socket.assigns.changes + 1)}

  def handle_event("toggle", %{"item" => "urls", "checked" => checked}, socket),
    do: {:noreply, assign(socket, urls: checked, changes: socket.assigns.changes + 1)}

  def handle_event("profile", %{"value" => value}, socket),
    do: {:noreply, assign(socket, profile: value, changes: socket.assigns.changes + 1)}

  # The server changes the state itself: no change event comes back.
  def handle_event("set", %{"bookmarks" => bookmarks, "profile" => profile}, socket),
    do: {:noreply, assign(socket, bookmarks: bookmarks == "true", profile: profile)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4" data-tick={@tick}>
      <.menubar
        id="options-bar"
        label={dgettext("examples", "Browser")}
        class="w-fit"
        {menubar_state(checked: %{"bookmarks" => @bookmarks, "urls" => @urls}, values: %{"profile" => @profile})}
      >
        <.menubar_menu>
          <.menubar_trigger id="options-bar-view">{dgettext("examples", "View")}</.menubar_trigger>
          <.menubar_content>
            <.menubar_checkbox_item
              value="bookmarks"
              checked={@bookmarks}
              on_change="toggle"
              target={@myself}
            >
              {dgettext("examples", "Always Show Bookmarks Bar")}
            </.menubar_checkbox_item>
            <.menubar_checkbox_item
              value="urls"
              checked={@urls}
              on_change="toggle"
              target={@myself}
            >
              {dgettext("examples", "Always Show Full URLs")}
            </.menubar_checkbox_item>
            <.menubar_separator />
            <.menubar_item inset>
              {dgettext("examples", "Reload")}
              <.menubar_shortcut>{"⌘R"}</.menubar_shortcut>
            </.menubar_item>
            <.menubar_item inset disabled>
              {dgettext("examples", "Force Reload")}
              <.menubar_shortcut>{"⇧⌘R"}</.menubar_shortcut>
            </.menubar_item>
          </.menubar_content>
        </.menubar_menu>
        <.menubar_menu>
          <.menubar_trigger id="options-bar-profiles">
            {dgettext("examples", "Profiles")}
          </.menubar_trigger>
          <.menubar_content>
            <.menubar_radio_group
              name="profile"
              value={@profile}
              on_change="profile"
              target={@myself}
            >
              <.menubar_radio_item value="andy">{"Andy"}</.menubar_radio_item>
              <.menubar_radio_item value="benoit">{"Benoit"}</.menubar_radio_item>
              <.menubar_radio_item value="luis">{"Luis"}</.menubar_radio_item>
            </.menubar_radio_group>
            <.menubar_separator />
            <.menubar_item inset>{dgettext("examples", "Edit...")}</.menubar_item>
            <.menubar_separator />
            <.menubar_item inset>{dgettext("examples", "Add Profile...")}</.menubar_item>
          </.menubar_content>
        </.menubar_menu>
      </.menubar>
      <div class="flex flex-wrap gap-2">
        <.button
          id="options-set-on"
          variant="outline"
          size="sm"
          phx-click="set"
          phx-value-bookmarks="true"
          phx-value-profile="luis"
          phx-target={@myself}
        >
          {dgettext("examples", "Bookmarks on, profile Luis")}
        </.button>
      </div>
      <p id="options-bar-state" class="text-sm text-muted-foreground">
        {dgettext("examples", "Bookmarks: %{bookmarks}, full URLs: %{urls}, profile: %{profile}",
          bookmarks: to_string(@bookmarks),
          urls: to_string(@urls),
          profile: @profile
        )}
      </p>
      <p id="options-bar-changes" class="text-sm text-muted-foreground" data-count={@changes}>
        {dgettext("examples", "Changes made in the menus: %{count}", count: @changes)}
      </p>
    </div>
    """
  end
end
