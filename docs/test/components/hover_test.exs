defmodule MojaUIDocs.Components.HoverTest do
  # The option `hover`, which is the same in every component that has it.
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{
    Avatar,
    Badge,
    BarList,
    Button,
    Card,
    Carousel,
    Empty,
    IconTile,
    Item,
    NavigationMenu,
    Stat,
    TimeChart
  }

  # Calls a function component as a template does: with its defaults.
  defp call(fun, assigns) do
    info = Function.info(fun)
    %{attrs: attrs, slots: slots} = info[:module].__components__()[info[:name]]

    defaults =
      for(
        %{name: name, opts: opts} <- attrs,
        Keyword.has_key?(opts, :default),
        do: {name, opts[:default]}
      ) ++
        for(%{type: :global, name: name} <- attrs, do: {name, %{}}) ++
        for %{name: name} <- slots, do: {name, []}

    slot = %{__slot__: :inner_block, inner_block: fn _, _ -> "x" end}
    given = Map.new([inner_block: [slot]] ++ assigns)
    render_component(fun, Map.merge(Map.new(defaults), given))
  end

  # The function, what it needs, and what `hover` may be.
  defp parts do
    bars = [title: "T", items: [%{label: "a", value: 1}]]
    chart = [title: "T", x_label: "H", series: [%{name: "S", color: "primary"}]]

    [
      {&Avatar.avatar/1, [], ~w(grow)},
      {&Avatar.avatar_group/1, [], ~w(spread)},
      {&Badge.badge/1, [href: "/"], ~w(grow)},
      {&BarList.bar_list/1, bars, ~w(dim)},
      {&Button.button/1, [], ~w(nudge nudge-back)},
      {&Button.button/1, [href: "/"], ~w(nudge nudge-back)},
      {&Button.button/1, [state: "idle"], ~w(nudge nudge-back)},
      {&Card.card/1, [id: "c"], ~w(lift light)},
      {&Carousel.carousel_thumbnail/1, [index: 0], ~w(grow)},
      {&Empty.empty_media/1, [variant: "stack"], ~w(spread)},
      {&IconTile.icon_tile/1, [], ~w(grow tilt)},
      {&Item.item/1, [], ~w(lift nudge)},
      {&Item.item/1, [href: "/"], ~w(lift nudge)},
      {&NavigationMenu.navigation_menu_link/1, [for: "n", href: "/"], ~w(lift nudge)},
      {&Stat.stat/1, [label: "L", value: 1], ~w(grow)},
      {&TimeChart.time_chart/1, chart ++ [data: [%{label: "1", values: [1]}]], ~w(dim)}
    ]
  end

  test "nothing asks for movement by default" do
    for {fun, needs, _} <- parts() do
      html = call(fun, needs)
      refute html =~ "data-hover", inspect(fun)
      refute html =~ "phx-hook", inspect(fun)
    end
  end

  test "each value is written once, for the theme, and an unknown one raises" do
    for {fun, needs, values} <- parts() do
      for value <- values do
        html = call(fun, needs ++ [hover: value])

        assert length(String.split(html, ~s(data-hover="#{value}"))) == 2,
               "#{inspect(fun)} #{value}"

        refute html =~ ~r/hover:-?(translate|scale|rotate)/, inspect(fun)
      end

      assert_raise ArgumentError, fn -> call(fun, needs ++ [hover: "bounce"]) end
    end
  end

  test "the light of a card has a script, and needs an id" do
    html = call(&Card.card/1, id: "c", hover: "light")
    assert attr_of(html, "#c", "phx-hook") =~ "Light"
    assert "isolate" in classes(html, "#c")
    assert_raise ArgumentError, ~r/`id`/, fn -> call(&Card.card/1, hover: "light") end
  end

  test "a card that rises keeps its shadow and colours in the transition" do
    classes = classes(call(&Card.card/1, id: "c", hover: "lift", interactive: true), "#c")
    transition = Enum.filter(classes, &String.starts_with?(&1, "transition"))
    assert transition == ["transition-[translate,border-color,box-shadow,background-color]"]
    assert "relative" in classes
  end

  test "movement is not offered where nothing can follow it" do
    assert_raise ArgumentError, ~r/link/, fn -> call(&Badge.badge/1, hover: "grow") end
    assert_raise ArgumentError, ~r/stack/, fn -> call(&Empty.empty_media/1, hover: "spread") end
  end

  test "a group spreads as far as its avatars overlap" do
    for {spacing, step} <- [{"tight", "0.75rem"}, {"default", "0.5rem"}, {"loose", "0.25rem"}] do
      html = call(&Avatar.avatar_group/1, spacing: spacing, hover: "spread")
      assert "[--spread:#{step}]" in classes(html, "[data-slot=avatar-group]")
    end

    refute call(&Avatar.avatar_group/1, []) =~ "--spread"
  end
end
