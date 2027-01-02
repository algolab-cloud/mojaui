defmodule Parity.Cases.CodeBlock do
  use Parity.Cases
  import MojaUI.Components.CodeBlock

  def cases do
    assigns = %{}

    [
      {"sm no copy footer",
       ~H"""
       <.code_block id="cb1" code="echo hi" title="shell" size="sm" copy={false}>
         <:footer><span class="text-xs text-muted-foreground">Footer note</span></:footer>
       </.code_block>
       """},
      {"lines and custom labels",
       ~H"""
       <.code_block
         id="cb2"
         code={"a\nb\nc"}
         lines={[[{"hl-k", "a"}], [{nil, "b"}], [{nil, "c"}]]}
         max_lines={1}
         expandable
         copy_label="Copy it"
         copied_text="Done"
         failed_text="Nope"
         more_label="Open"
         less_label="Close"
       />
       """}
    ]
  end
end
