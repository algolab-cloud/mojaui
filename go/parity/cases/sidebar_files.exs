defmodule Parity.Cases.SidebarFiles do
  use Parity.Cases
  import MojaUI.Components.SidebarFiles

  def cases do
    assigns = %{
      files: [
        %{
          value: "src",
          label: "src",
          children: [
            %{value: "src/app.ex", label: "app.ex", patch: "?file=src/app.ex"},
            %{value: "src/util.ex", label: "util.ex", href: "/src/util.ex"}
          ]
        },
        %{value: "README.md", label: "README.md", href: "/README.md"}
      ],
      changes: [
        %{value: "src/app.ex", label: "app.ex", state: "modified", patch: "?file=src/app.ex"},
        %{value: "src/new.ex", label: "new.ex", state: "added", href: "/new"},
        %{value: "src/old.ex", label: "old.ex", state: "deleted", href: "/old"}
      ]
    }

    [
      {"files and changes with auto-expanded path",
       ~H"""
       <.sidebar_files
         id="sfi"
         files={@files}
         current="src/app.ex"
         changes={@changes}
         files_title="Code"
         changes_title="Git"
       >
         <p>Editor</p>
       </.sidebar_files>
       """},
      {"loading state",
       ~H"""
       <.sidebar_files id="sfi2" files={[]} loading cookie={false} shortcut={false}>
         <p>Wait</p>
       </.sidebar_files>
       """}
    ]
  end
end
