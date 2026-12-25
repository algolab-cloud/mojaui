defmodule MojaUIDocs.Components.PlacementTest do
  @moduledoc "Side and alignment, for every popup that takes them."
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Combobox
  import MojaUI.Components.ContextMenu
  import MojaUI.Components.DatePicker
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.HoverCard
  import MojaUI.Components.Select
  import MojaUI.Components.Tooltip

  defp place(html, tag),
    do: Enum.map(~w(side align align-offset), &attr_of(html, tag, &1))

  test "the defaults" do
    assigns = %{}

    for {html, tag, want} <- [
          {~H|<.select id="x" label="X" options={["a"]} />|, "ui-select-content",
           ["bottom", "start", nil]},
          {~H|<.combobox id="x" label="X" options={["a"]} />|, "ui-combobox-content",
           ["bottom", "start", nil]},
          {~H|<.date_picker id="x" label="X" />|, "ui-popover-content", ["bottom", "start", nil]},
          {~H|<.context_menu_content>x</.context_menu_content>|, "ui-menu-content",
           ["bottom", "start", "0"]},
          {~H|<.dropdown_menu_content>x</.dropdown_menu_content>|, "ui-menu-content",
           ["bottom", "start", "0"]},
          {~H|<.hover_card_content>x</.hover_card_content>|, "ui-hover-card-content",
           ["bottom", "start", "0"]},
          {~H|<.tooltip_content>x</.tooltip_content>|, "ui-tooltip-content",
           ["top", "center", "0"]}
        ],
        do: assert(place(rendered_to_string(html), tag) == want, tag)
  end

  test "another side, alignment and offset" do
    assigns = %{}

    for {html, tag, want} <- [
          {~H|<.select id="x" label="X" options={["a"]} side="top" align="end" />|,
           "ui-select-content", ["top", "end", nil]},
          {~H|<.combobox id="x" label="X" options={["a"]} side="top" align="end" />|,
           "ui-combobox-content", ["top", "end", nil]},
          {~H|<.date_picker id="x" label="X" side="top" align="end" />|, "ui-popover-content",
           ["top", "end", nil]},
          {~H|<.context_menu_content side="top" align="end" align_offset={3}>x</.context_menu_content>|,
           "ui-menu-content", ["top", "end", "3"]},
          {~H|<.dropdown_menu_content side="top" align="end" align_offset={3}>x</.dropdown_menu_content>|,
           "ui-menu-content", ["top", "end", "3"]},
          {~H|<.hover_card_content side="top" align="end" align_offset={3}>x</.hover_card_content>|,
           "ui-hover-card-content", ["top", "end", "3"]},
          {~H|<.tooltip_content side="left" align="end" align_offset={3}>x</.tooltip_content>|,
           "ui-tooltip-content", ["left", "end", "3"]}
        ],
        do: assert(place(rendered_to_string(html), tag) == want, tag)
  end

  test "the examples in both languages" do
    for {module, en, sw} <- [
          {MojaUI.Examples.Select.Position, "Opens upwards", "Hufunguka juu"},
          {MojaUI.Examples.HoverCard.Position, "Branch in Arusha", "Tawi la Arusha"}
        ],
        {locale, text} <- [{"en", en}, {"sw", sw}] do
      with_locale(locale, fn -> assert render_component(module, id: "e") =~ text end)
    end
  end
end
