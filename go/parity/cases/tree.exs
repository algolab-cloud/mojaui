defmodule Parity.Cases.Tree do
  use Parity.Cases
  import MojaUI.Components.Tree

  def cases do
    items = [
      %{
        value: "a",
        label: "Alpha",
        icon: "folder",
        children: [
          %{value: "a1", label: "One"},
          %{value: "a2", label: "Two", disabled: true}
        ]
      },
      %{value: "b", label: "Beta", lazy: true, failed: true}
    ]

    assigns = %{items: items}

    [
      {"single with name",
       ~H|<.tree id="t" label="Tree" name="pick" value="a1" items={@items} />|},
      {"multiple empty with name",
       ~H|<.tree id="t" label="Tree" choice="multiple" name="picks" value={[]} items={@items} />|},
      {"none with href",
       ~H"""
       <.tree
         id="t"
         aria-labelledby="heading"
         choice="none"
         value="home"
         items={[%{value: "home", label: "Home", href: "/home"}]}
       />
       """},
      {"guides sm animate open",
       ~H|<.tree id="t" label="Tree" guides size="sm" animate open={["a"]} items={@items} />|}
    ]
  end
end
