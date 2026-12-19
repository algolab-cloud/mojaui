defmodule HostWeb.Widgets do
  @moduledoc """
  Two widgets built on the fake package's UI SDK elements (proof M0-02).

  Each component carries the import of its own JavaScript in a
  `Phoenix.LiveView.ColocatedJS` script. The script is extracted at compile
  time to `_build/<env>/phoenix-colocated/host/` and listed in the
  `moja_ui.js` manifest, which `app_colocated.js` imports. The `app.js` and
  `app_split.js` bundles do not import that manifest and get the elements
  through `assets/js/moja_ui.js` and a direct import instead.
  """
  use Phoenix.Component

  attr :id, :string, required: true

  def select_demo(assigns) do
    ~H"""
    <script :type={Phoenix.LiveView.ColocatedJS} manifest="moja_ui.js">
      import "fake_pkg/select"
    </script>
    <div id={@id} phx-update="ignore">
      <ui-select id={"#{@id}-select"} name="role" placeholder="Choose a role">
        <ui-select-label>Role</ui-select-label>
        <ui-select-trigger>
          <button type="button" id={"#{@id}-trigger"} class="btn">
            <ui-select-value></ui-select-value>
          </button>
        </ui-select-trigger>
        <ui-select-content class="menu bg-base-200 rounded-box">
          <ui-select-item value="viewer">Viewer</ui-select-item>
          <ui-select-item value="editor">Editor</ui-select-item>
          <ui-select-item value="owner">Owner</ui-select-item>
        </ui-select-content>
      </ui-select>
    </div>
    """
  end

  attr :id, :string, required: true

  def menu_demo(assigns) do
    ~H"""
    <script :type={Phoenix.LiveView.ColocatedJS} manifest="moja_ui.js">
      import "fake_pkg/menu"
    </script>
    <div id={@id} phx-update="ignore">
      <ui-menu id={"#{@id}-menu"}>
        <ui-menu-trigger>
          <button type="button" id={"#{@id}-trigger"} class="btn">Actions</button>
        </ui-menu-trigger>
        <ui-menu-content class="menu bg-base-200 rounded-box">
          <ui-menu-item value="rename">Rename</ui-menu-item>
          <ui-menu-item value="duplicate">Duplicate</ui-menu-item>
        </ui-menu-content>
      </ui-menu>
    </div>
    """
  end
end
