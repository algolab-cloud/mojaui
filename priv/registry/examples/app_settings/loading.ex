defmodule MojaUI.Examples.AppSettings.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AppSettings

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "While a section loads")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "profile")

    ~H"""
    <div id={@id} class="w-full">
      <.app_settings id={"#{@id}-block"} sections={sections()} section={@page} loading>
        <span></span>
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
