defmodule Parity.Cases.ScrollSpy do
  use Parity.Cases
  import MojaUI.Components.ScrollSpy

  def cases do
    items = [
      %{label: "One", id: "one", level: 1},
      %{label: "Two", id: "two", level: 2},
      %{label: "Three", id: "three", level: 3}
    ]

    looks =
      for orientation <- ~w(vertical horizontal),
          variant <- ~w(line fill soft) do
        assigns = %{orientation: orientation, variant: variant, items: items}

        {"#{orientation} #{variant}",
         ~H|<.scroll_spy id="s" items={@items} orientation={@orientation} variant={@variant} />|}
      end

    assigns = %{items: items}

    looks ++
      [
        {"empty", ~H|<.scroll_spy id="s" items={[]} />|},
        {"value and instant",
         ~H|<.scroll_spy id="s" items={@items} value="two" smooth={false} offset={0} size="sm" />|},
        {"title and lg",
         ~H|<.scroll_spy id="s" items={@items} title="Contents" size="lg" class="w-48" />|}
      ]
  end
end
