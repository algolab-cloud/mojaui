defmodule Parity.Cases.CopyButton do
  use Parity.Cases
  import MojaUI.Components.CopyButton

  def cases do
    assigns = %{}

    [
      {"icon", ~H|<.copy_button id="c" value="a b" />|},
      {"label", ~H|<.copy_button id="c" value="a b" show_label />|},
      {"own words",
       ~H"""
       <.copy_button
         id="c"
         value="a"
         label="Copy it"
         copied_label="Done"
         failed_label="No"
         variant="outline"
         size="icon-lg"
         class="size-12"
         disabled
       />
       """}
    ]
  end
end
