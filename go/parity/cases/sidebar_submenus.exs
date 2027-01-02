defmodule Parity.Cases.SidebarSubmenus do
  use Parity.Cases
  import MojaUI.Components.SidebarSubmenus

  def cases do
    assigns = %{
      items: [
        %{
          id: "docs",
          label: "Docs",
          icon: "folder",
          href: "/docs",
          open: true,
          children: [
            %{id: "intro", label: "Intro", href: "/docs/intro"},
            %{id: "api", label: "API", patch: "?page=api", count: 2}
          ]
        },
        %{id: "about", label: "About", icon: "info", href: "/about", count: 1}
      ]
    }

    [
      {"collapsible with search and current child",
       ~H"""
       <.sidebar_submenus id="sm" brand="Guide" items={@items} current="api" search="" on_search="find">
         <p>Body</p>
       </.sidebar_submenus>
       """},
      {"open submenus with linked parent",
       ~H"""
       <.sidebar_submenus
         id="sm2"
         items={@items}
         current="docs"
         submenus="open"
         cookie={false}
         shortcut={false}
       >
         <p>Body</p>
       </.sidebar_submenus>
       """},
      {"empty without search",
       ~H"""
       <.sidebar_submenus id="sm3" items={[]}>
         <p>Empty</p>
       </.sidebar_submenus>
       """},
      {"empty with search query",
       ~H"""
       <.sidebar_submenus id="sm4" items={[]} search="zzz" on_search="find">
         <p>No match</p>
       </.sidebar_submenus>
       """},
      {"loading state",
       ~H"""
       <.sidebar_submenus id="sm5" items={[]} loading>
         <p>Wait</p>
       </.sidebar_submenus>
       """},
      {"sub_nav with rail dropdowns",
       ~H"""
       <.sub_nav id="sn" items={@items} current="api" sb={%{mobile: false, suffix: ""}} rail />
       """}
    ]
  end
end
