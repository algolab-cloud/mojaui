defmodule Parity.Cases.SidebarDropdown do
  use Parity.Cases
  import MojaUI.Components.SidebarDropdown

  def cases do
    assigns = %{
      items: [
        %{
          id: "docs",
          label: "Docs",
          icon: "folder",
          children: [
            %{id: "intro", label: "Intro", patch: "?page=intro"},
            %{id: "api", label: "API", href: "/api"}
          ]
        },
        %{id: "help", label: "Help", icon: "life-buoy", href: "/help"}
      ]
    }

    [
      {"default with note and active child",
       ~H"""
       <.sidebar_dropdown id="sdr" brand="Book" items={@items} current="intro">
         <:note :let={sb}>
           <p id={"n" <> sb.suffix}>Tip</p>
         </:note>
         <p>Body</p>
       </.sidebar_dropdown>
       """},
      {"empty items",
       ~H"""
       <.sidebar_dropdown id="sdr2" items={[]} cookie={false} shortcut={false}>
         <p>Empty</p>
       </.sidebar_dropdown>
       """},
      {"loading state",
       ~H"""
       <.sidebar_dropdown id="sdr3" items={[]} loading>
         <p>Wait</p>
       </.sidebar_dropdown>
       """}
    ]
  end
end
