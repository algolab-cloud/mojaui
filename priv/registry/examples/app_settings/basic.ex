defmodule MojaUI.Examples.AppSettings.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AppSettings
  import MojaUI.Components.Button
  import MojaUI.Components.Input
  import MojaUI.Components.NativeSelect
  import MojaUI.Components.Switch

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Sections, rows and a bar to save")

  @saved %{
    "name" => "Asha K.",
    "email" => "asha@example.com",
    "language" => "en",
    "day" => "true",
    "news" => "false"
  }

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, saved: @saved, values: @saved)}

  @impl true
  def handle_event("change", %{"prefs" => params}, socket),
    do: {:noreply, update(socket, :values, &Map.merge(&1, Map.take(params, Map.keys(@saved))))}

  # An example only: a host saves the values here.
  def handle_event("save", _params, socket),
    do: {:noreply, assign(socket, saved: socket.assigns.values)}

  def handle_event("discard", _params, socket),
    do: {:noreply, assign(socket, values: socket.assigns.saved)}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "profile")

    ~H"""
    <div id={@id} class="w-full">
      <.app_settings
        id={"#{@id}-block"}
        sections={sections()}
        section={@page}
        description={dgettext("examples", "Your account, and how the app works for you.")}
        class="min-h-160"
      >
        <.form
          :let={f}
          for={to_form(@values, as: "prefs", id: "#{@id}-prefs")}
          id={"#{@id}-form"}
          phx-change="change"
          phx-submit="save"
          phx-target={@myself}
          class="flex flex-1 flex-col gap-10"
        >
          <.settings_group
            :if={@page == "profile"}
            title={dgettext("examples", "Profile")}
            description={dgettext("examples", "The people you work with see this.")}
          >
            <.setting label={dgettext("examples", "Name")} for={f[:name].id} stacked>
              <.input field={f[:name]} autocomplete="name" />
            </.setting>
            <.setting
              label={dgettext("examples", "Email")}
              description={dgettext("examples", "Receipts go here too.")}
              for={f[:email].id}
              stacked
            >
              <.input field={f[:email]} type="email" autocomplete="email" />
            </.setting>
            <.setting label={dgettext("examples", "Language")} for={f[:language].id} stacked>
              <.native_select field={f[:language]} options={[{"English", "en"}, {"Kiswahili", "sw"}]} />
            </.setting>
          </.settings_group>

          <.settings_group
            :if={@page in ["profile", "alerts"]}
            title={dgettext("examples", "Notifications")}
            description={dgettext("examples", "What we tell you by email.")}
          >
            <.setting
              label={dgettext("examples", "Daily summary")}
              description={dgettext("examples", "One email every evening.")}
              for={f[:day].id}
            >
              <.switch field={f[:day]} />
            </.setting>
            <.setting
              label={dgettext("examples", "News about the app")}
              description={dgettext("examples", "A few times a year.")}
              for={f[:news].id}
            >
              <.switch field={f[:news]} />
            </.setting>
          </.settings_group>

          <.settings_group
            :if={@page == "profile"}
            title={dgettext("examples", "Close the account")}
            danger
          >
            <.setting
              label={dgettext("examples", "Delete everything")}
              description={
                dgettext("examples", "Orders, customers and files. This cannot be undone.")
              }
            >
              <.button type="button" variant="destructive" size="sm" class="max-sm:h-10">
                {dgettext("examples", "Delete")}
              </.button>
            </.setting>
          </.settings_group>

          <p :if={@page not in ["profile", "alerts"]} class="text-sm text-muted-foreground">
            {dgettext("examples", "The fields of this section go here.")}
          </p>

          <.save_bar
            :if={@values != @saved}
            form={"#{@id}-form"}
            on_discard="discard"
            target={@myself}
          />
        </.form>
      </.app_settings>
    </div>
    """
  end

  defp sections do
    [
      %{
        id: "profile",
        label: dgettext("examples", "Profile"),
        icon: "user",
        patch: "?page=profile"
      },
      %{
        id: "alerts",
        label: dgettext("examples", "Notifications"),
        icon: "bell",
        patch: "?page=alerts"
      },
      %{
        id: "look",
        label: dgettext("examples", "Appearance"),
        icon: "palette",
        patch: "?page=look"
      },
      %{
        id: "members",
        label: dgettext("examples", "Members"),
        icon: "users",
        patch: "?page=members"
      },
      %{
        id: "billing",
        label: dgettext("examples", "Billing"),
        icon: "credit-card",
        patch: "?page=billing"
      }
    ]
  end
end
