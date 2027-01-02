defmodule Parity.Cases.Command do
  use Parity.Cases
  import MojaUI.Components.Command

  def cases do
    assigns = %{}

    [
      {"links, keywords, disabled and custom empty",
       ~H"""
       <.command id="cmd" on_select="run" class="border">
         <.command_input for="cmd" placeholder="Find…" label="Find command" disabled />
         <.command_empty for="cmd">Nothing found</.command_empty>
         <.command_list for="cmd" class="max-h-48">
           <.command_group for="cmd" key="nav group">
             <.command_item
               for="cmd"
               value="go home"
               label="Go home"
               keywords="index main"
               navigate="/home"
             >
               Home
             </.command_item>
             <.command_item for="cmd" value="next%page" patch="/items?p=2" icon="arrow-right">
               Next
             </.command_item>
             <.command_item for="cmd" value="ext" href="/file.txt" disabled>
               File
             </.command_item>
           </.command_group>
           <.command_separator for="cmd" id="cmd-sep-2" />
         </.command_list>
       </.command>
       """},
      {"dialog defaults and open",
       ~H"""
       <.command_dialog
         id="cmd-dlg"
         open
         label="Quick jump"
         description="Pick a page"
         trigger_class="max-w-xs"
       >
         <.command_input for="cmd-dlg" autofocus />
         <.command_empty for="cmd-dlg" />
         <.command_list for="cmd-dlg">
           <.command_item for="cmd-dlg" value="one">One</.command_item>
         </.command_list>
       </.command_dialog>
       """}
    ]
  end
end
