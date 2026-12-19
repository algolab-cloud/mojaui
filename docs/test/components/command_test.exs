defmodule MojaUIDocs.Components.CommandTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Command

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  defp render_command(assigns) do
    rendered_to_string(~H"""
    <.command id="palette" on_select="run" target={@target} {@attrs}>
      <.command_input for="palette" />
      <.command_empty for="palette" />
      <.command_list for="palette">
        <.command_group for="palette" key="suggestions" heading="Suggestions">
          <.command_item for="palette" value="calendar" icon="calendar">
            Calendar
          </.command_item>
          <.command_item
            for="palette"
            value="settings"
            icon="settings"
            shortcut="mod+s"
            keywords="preferences config"
          >
            Settings
          </.command_item>
          <.command_item for="palette" value="billing" hint="mod+b">
            Billing
          </.command_item>
          <.command_item for="palette" value="home" navigate="/home">
            Home
          </.command_item>
          <.command_item for="palette" value="off" disabled>
            Disabled
          </.command_item>
        </.command_group>
        <.command_separator for="palette" />
        <.command_separator for="palette" id="palette-sep-2" />
      </.command_list>
    </.command>
    """)
  end

  defp command_html(attrs \\ []), do: render_command(%{target: nil, attrs: Map.new(attrs)})

  defp render_dialog(assigns) do
    rendered_to_string(~H"""
    <.command_dialog
      id="palette"
      shortcut="mod+k"
      open={@open}
      on_open_change="palette-open"
      on_select="run"
      target={@target}
      {@attrs}
    >
      <.command_input for="palette" autofocus />
      <.command_empty for="palette" />
      <.command_list for="palette">
        <.command_item for="palette" value="calendar" icon="calendar">
          Calendar
        </.command_item>
      </.command_list>
    </.command_dialog>
    """)
  end

  defp dialog_html(attrs \\ [], open \\ false) do
    render_dialog(%{target: nil, open: open, attrs: Map.new(attrs)})
  end

  defp ignore_ops(html, selector) do
    html
    |> attr_of(selector, "phx-mounted")
    |> JSON.decode!()
    |> Enum.filter(fn [op, _] -> op == "ignore_attrs" end)
    |> Enum.map(fn [_, args] -> args end)
  end

  describe "ids" do
    test "every part derives its id from the root id" do
      html = command_html()

      for id <-
            ~w(palette palette-command palette-command-input-wrap palette-command-input
               palette-command-list palette-command-empty
               palette-command-group-suggestions
               palette-command-group-palette-command-group-suggestions
               palette-command-option-calendar palette-command-option-calendar-icon
               palette-command-option-calendar-text
               palette-command-option-settings-shortcut
               palette-command-option-billing-hint
               palette-command-separator palette-sep-2) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end
    end

    test "the dialog's parts take the dialog's id" do
      html = dialog_html()

      for id <-
            ~w(palette palette-dialog palette-trigger palette-trigger-button
               palette-trigger-shortcut palette-backdrop palette-content palette-title
               palette-description palette-command palette-command-input-wrap
               palette-command-input palette-command-list palette-command-empty
               palette-command-option-calendar) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end
    end

    test "spaces and percents in a key or a value are percent-encoded in ids" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.command id="c">
          <.command_list for="c">
            <.command_group for="c" key="quick picks">
              <.command_item for="c" value="two words">Two</.command_item>
            </.command_group>
          </.command_list>
        </.command>
        """)

      assert attr_of(html, ~s([id="c-command-group-quick%20picks"]), "id") ==
               "c-command-group-quick%20picks"

      assert attr_of(html, ~s([id="c-command-option-two%20words"]), "id") ==
               "c-command-option-two%20words"
    end
  end

  describe "the attrs strategy" do
    test "the root is a plain attrs wrapper carrying on_select; patches can pass through" do
      html = command_html()

      assert attr_of(html, "#palette", "data-moja-root") == "attrs"
      assert attr_of(html, "#palette", "data-moja-id") == "palette"
      assert classes(html, "#palette") == ["contents"]
      refute attr_of(html, "#palette", "phx-update") == "ignore"

      assert [%{"event" => "run"} | _] =
               html
               |> attr_of("#palette", "data-moja-on-select")
               |> JSON.decode!()
               |> Enum.filter(fn [op, _] -> op == "push" end)
               |> Enum.map(fn [_, args] -> args end)
    end

    test "target lands on the push" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.command id="palette" on_select="run" target="#comp">
          <.command_list for="palette">
            <.command_item for="palette" value="a">A</.command_item>
          </.command_list>
        </.command>
        """)

      assert [%{"event" => "run", "target" => "#comp"} | _] =
               html
               |> attr_of("#palette", "data-moja-on-select")
               |> JSON.decode!()
               |> Enum.filter(fn [op, _] -> op == "push" end)
               |> Enum.map(fn [_, args] -> args end)
    end

    test "every UI SDK tag carries the ignore list; the native input and link too" do
      html = command_html()
      tags = Regex.scan(~r{<ui-[a-z-]+[^>]*>}s, html)
      assert tags != []

      for [tag] <- tags do
        assert tag =~ "phx-mounted", tag
      end

      for selector <-
            ~w(ui-command ui-command-input #palette-command-input ui-command-list
               ui-command-empty ui-command-group ui-command-group-label
               ui-command-item ui-command-item-icon ui-command-item-text
               ui-command-shortcut ui-command-separator #palette-command-option-home) do
        assert [%{"attrs" => attrs} | _] = ignore_ops(html, selector), selector
        assert attrs == @ignored, selector
        assert "style" in attrs
      end
    end

    test "the dialog's own UI SDK tags carry the ignore list" do
      html = dialog_html()
      tags = Regex.scan(~r{<ui-[a-z-]+[^>]*>}s, html)
      assert tags != []

      for [tag] <- tags do
        assert tag =~ "phx-mounted", tag
      end
    end

    test "the dialog wrapper carries open and both events" do
      html = dialog_html([], true)

      assert attr_of(html, "#palette", "data-moja-open") == "true"
      assert attr_of(html, "#palette", "data-moja-root") == "attrs"

      assert [%{"event" => "palette-open"} | _] =
               html
               |> attr_of("#palette", "data-moja-on-open-change")
               |> JSON.decode!()
               |> Enum.filter(fn [op, _] -> op == "push" end)
               |> Enum.map(fn [_, args] -> args end)

      assert [%{"event" => "run"} | _] =
               html
               |> attr_of("#palette", "data-moja-on-select")
               |> JSON.decode!()
               |> Enum.filter(fn [op, _] -> op == "push" end)
               |> Enum.map(fn [_, args] -> args end)
    end
  end

  describe "markup" do
    test "the element: shadcn's Command box; the caller's class merges" do
      el = classes(command_html(), "ui-command")

      for class <-
            ~w(flex h-full w-full flex-col overflow-hidden rounded-md bg-popover
               text-popover-foreground) do
        assert class in el, "#{class} missing from #{inspect(el)}"
      end

      wide = classes(command_html(class: "max-w-[450px]"), "ui-command")
      assert "max-w-[450px]" in wide
    end

    test "the input row: the field's box with the focus line, search icon, defaults" do
      html = command_html()

      row = classes(html, "[data-slot=command-input-wrapper]")
      assert "has-[input:focus-visible]:border-ring" in row
      assert "border-b" in row

      input = attr_of(html, "#palette-command-input", "aria-label")
      assert input == "Type a command or search…"

      assert attr_of(html, "#palette-command-input", "placeholder") ==
               "Type a command or search…"

      assert attr_of(html, "#palette-command-input", "autocomplete") == "off"
      assert attr_of(html, "#palette-command-input", "spellcheck") == "false"
      assert html =~ ~r{data-slot="command-input-wrapper".*?<svg[^>]*opacity-50}s
    end

    test "placeholder, label, autofocus and disabled" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.command id="c">
          <.command_input for="c" placeholder="Find…" label="Find a thing" autofocus disabled />
        </.command>
        """)

      assert attr_of(html, "#c-command-input", "placeholder") == "Find…"
      assert attr_of(html, "#c-command-input", "aria-label") == "Find a thing"
      assert attr_of(html, "#c-command-input", "autofocus") == ""
      assert attr_of(html, "#c-command-input", "disabled") == ""
    end

    test "items: value, label, keywords, disabled and shortcut are element attrs" do
      html = command_html()
      settings = ~s(ui-command-item[value="settings"])

      assert attr_of(html, settings, "keywords") == "preferences config"
      assert attr_of(html, settings, "shortcut") == "mod+s"
      assert attr_of(html, settings, "disabled") == nil
      assert attr_of(html, ~s(ui-command-item[value="off"]), "disabled") == ""

      item = classes(html, settings)

      for class <-
            ~w(flex items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-hidden
               select-none data-highlighted:bg-accent data-highlighted:text-accent-foreground
               data-disabled:pointer-events-none data-disabled:opacity-50) do
        assert class in item, "#{class} missing from #{inspect(item)}"
      end
    end

    test "a shortcut is shown by a ui-command-shortcut; a hint is display-only" do
      html = command_html()

      bound = attr_of(html, "#palette-command-option-settings-shortcut", "shortcut")
      assert bound == nil
      assert "ms-auto" in classes(html, "#palette-command-option-settings-shortcut")

      hint = attr_of(html, "#palette-command-option-billing-hint", "shortcut")
      assert hint == "mod+b"
      assert attr_of(html, ~s(ui-command-item[value="billing"]), "shortcut") == nil
    end

    test "a link item: as-child wrapper, the anchor carries the classes" do
      html = command_html()
      wrapper = ~s(ui-command-item[value="home"])

      assert attr_of(html, wrapper, "as-child") == ""
      assert classes(html, wrapper) == ["contents"]

      a = ~s(#palette-command-option-home)
      assert attr_of(html, a, "data-phx-link") == "redirect"
      assert "rounded-sm" in classes(html, a)
    end

    test "groups: a heading labels them; no heading, no label element" do
      html = command_html()

      assert attr_of(html, "#palette-command-group-suggestions", "data-slot") ==
               "command-group"

      assert attr_of(
               html,
               "#palette-command-group-palette-command-group-suggestions",
               "data-slot"
             ) ==
               "command-group-heading"

      heading = classes(html, "#palette-command-group-palette-command-group-suggestions")

      for class <- ~w(px-2 py-1.5 text-xs font-medium text-muted-foreground) do
        assert class in heading
      end

      assert html =~ ~r{command-group-heading[^>]*>\s*Suggestions\s*</ui-command-group-label>}

      assigns = %{}

      unnamed =
        rendered_to_string(~H"""
        <.command id="c">
          <.command_list for="c">
            <.command_group for="c" key="x">
              <.command_item for="c" value="a">A</.command_item>
            </.command_group>
          </.command_list>
        </.command>
        """)

      refute unnamed =~ "<ui-command-group-label"
    end

    test "the list scrolls; the separator is a hairline; the empty text is hidden until empty" do
      html = command_html()

      list = classes(html, "ui-command-list")

      for class <- ~w(max-h-[300px] overflow-x-hidden overflow-y-auto) do
        assert class in list
      end

      assert "-mx-1" in classes(html, "ui-command-separator")
      assert "h-px" in classes(html, "ui-command-separator")

      empty = classes(html, "ui-command-empty")
      assert "hidden" in empty
      assert "data-empty:block" in empty
      assert html =~ ~r{<ui-command-empty[^>]*>\s*No results\s*</ui-command-empty>}
    end
  end

  describe "the dialog" do
    test "the trigger is a button with the shortcut's key shown" do
      html = dialog_html()

      assert attr_of(html, "ui-dialog-trigger", "shortcut") == "mod+k"
      assert attr_of(html, "#palette-trigger-button", "type") == "button"

      assert attr_of(html, "#palette-trigger-shortcut", "id") ==
               "palette-trigger-shortcut"

      assert html =~ "Search…"
    end

    test "no shortcut: no key hint in the trigger" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.command_dialog id="palette" on_select="run">
          <.command_list for="palette">
            <.command_item for="palette" value="a">A</.command_item>
          </.command_list>
        </.command_dialog>
        """)

      refute html =~ "ui-dialog-shortcut"
      refute html =~ "shortcut="
    end

    test "the command inside gets the dialog's taller rows and bigger icons" do
      html = dialog_html()
      el = classes(html, "ui-command")

      assert "**:data-[slot=command-input-wrapper]:h-12" in el
      assert "[&_[data-slot=command-item]]:py-3" in el
      assert "[&_[data-slot=command-item]_svg]:size-5" in el

      assert "p-0" in classes(html, "#palette-content")
      assert "overflow-hidden" in classes(html, "#palette-content")
      assert attr_of(html, "#palette-content", "hidden") == ""
    end

    test "the trigger slot replaces the default label" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.command_dialog id="palette" on_select="run">
          <:trigger>Commands</:trigger>
          <.command_list for="palette">
            <.command_item for="palette" value="a">A</.command_item>
          </.command_list>
        </.command_dialog>
        """)

      assert html =~ "Commands"
      refute html =~ "Search…"
    end

    test "label and description default, sr-only, in English" do
      html = dialog_html()
      assert html =~ ~r{<ui-dialog-title[^>]*>\s*Command palette\s*</ui-dialog-title>}
      assert html =~ ~r{Search for a command to run}
      assert "sr-only" in classes(html, "#palette-title")
      assert "sr-only" in classes(html, "#palette-description")
    end
  end

  describe "text" do
    test "the English defaults" do
      html = command_html()
      assert html =~ "Type a command or search…"
      assert html =~ ~r{>\s*No results\s*<}
    end

    test "the Kiswahili defaults" do
      with_locale("sw", fn ->
        html = command_html()
        assert html =~ "Andika amri au tafuta…"
        assert html =~ ~r{>\s*Hakuna matokeo\s*<}
      end)
    end

    test "the dialog's accessible strings in Kiswahili" do
      with_locale("sw", fn ->
        html = dialog_html()
        assert html =~ "Palet ya amri"
        assert html =~ "Tafuta amri ya kuendesha"
        assert html =~ "Tafuta…"
      end)
    end
  end
end
