defmodule MojaUI.Examples.Tabs.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tabs
  import MojaUI.Components.Button
  import MojaUI.Components.Input
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Basic")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Panels that switch in the browser.")

  # No on_change: the selection lives in the browser.
  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm flex-col gap-6">
      <.tabs id="tabs-basic" value="account">
        <.tabs_list for="tabs-basic" label={dgettext("examples", "Account settings")}>
          <.tabs_trigger for="tabs-basic" value="account">
            {dgettext("examples", "Account")}
          </.tabs_trigger>
          <.tabs_trigger for="tabs-basic" value="password">
            {dgettext("examples", "Password")}
          </.tabs_trigger>
        </.tabs_list>
        <.tabs_content for="tabs-basic" value="account" selected>
          <div class="flex flex-col gap-6 rounded-xl border bg-card py-6 text-card-foreground shadow-sm">
            <div class="grid gap-1.5 px-6">
              <h3 class="leading-none font-semibold">{dgettext("examples", "Account")}</h3>
              <p class="text-sm text-muted-foreground">
                {dgettext(
                  "examples",
                  "Make changes to your account here. Click save when you're done."
                )}
              </p>
            </div>
            <div class="grid gap-6 px-6">
              <div class="grid gap-3">
                <.label for="tabs-basic-name">{dgettext("examples", "Name")}</.label>
                <.input id="tabs-basic-name" name="name" />
              </div>
              <div class="grid gap-3">
                <.label for="tabs-basic-username">{dgettext("examples", "Username")}</.label>
                <.input id="tabs-basic-username" name="username" />
              </div>
            </div>
            <div class="flex items-center px-6">
              <.button>{dgettext("examples", "Save changes")}</.button>
            </div>
          </div>
        </.tabs_content>
        <.tabs_content for="tabs-basic" value="password">
          <div class="flex flex-col gap-6 rounded-xl border bg-card py-6 text-card-foreground shadow-sm">
            <div class="grid gap-1.5 px-6">
              <h3 class="leading-none font-semibold">{dgettext("examples", "Password")}</h3>
              <p class="text-sm text-muted-foreground">
                {dgettext(
                  "examples",
                  "Change your password here. After saving, you'll be logged out."
                )}
              </p>
            </div>
            <div class="grid gap-6 px-6">
              <div class="grid gap-3">
                <.label for="tabs-basic-current">{dgettext("examples", "Current password")}</.label>
                <.input id="tabs-basic-current" name="current" type="password" />
              </div>
              <div class="grid gap-3">
                <.label for="tabs-basic-new">{dgettext("examples", "New password")}</.label>
                <.input id="tabs-basic-new" name="new" type="password" />
              </div>
            </div>
            <div class="flex items-center px-6">
              <.button>{dgettext("examples", "Save password")}</.button>
            </div>
          </div>
        </.tabs_content>
      </.tabs>
    </div>
    """
  end
end
