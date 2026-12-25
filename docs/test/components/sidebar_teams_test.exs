defmodule MojaUIDocs.Components.SidebarTeamsTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarTeams

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{teams: [%{id: "n", name: "North"}, %{id: "s", name: "South"}]}, extra)

    rendered_to_string(~H"""
    <SidebarTeams.sidebar_teams
      id="app"
      teams={@teams}
      team={assigns[:team]}
      on_team="team"
      items={[]}
      projects={assigns[:projects]}
    >
      <:project_menu :let={p}>menu of {p.id}</:project_menu>
      x
    </SidebarTeams.sidebar_teams>
    """)
  end

  test "the switcher shows the chosen team, or else the first" do
    name = &(&1 |> LazyHTML.from_fragment() |> LazyHTML.query("#app-team") |> LazyHTML.text())
    assert name.(page()) =~ "North"
    assert name.(page(%{team: "s"})) =~ "South"
  end

  test "one team has no switcher" do
    html = page(%{teams: [%{id: "n", name: "North"}]})
    refute html =~ "app-teams"
    assert html =~ "North"
  end

  test "a project has a menu that knows it, and no projects says so" do
    html =
      with_locale("en", fn -> page(%{projects: [%{id: "p1", label: "Move", patch: "?p"}]}) end)

    assert html =~ "menu of p1"
    assert html =~ ~s(aria-label="More for Move")
    assert with_locale("en", fn -> page(%{projects: []}) end) =~ "Nothing yet"
    refute page() =~ "Projects"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page(%{projects: []}) =~ "Projects" end)
    with_locale("sw", fn -> assert page(%{projects: []}) =~ "Miradi" end)
  end
end
