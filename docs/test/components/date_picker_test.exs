defmodule MojaUIDocs.Components.DatePickerTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.DatePicker

  defp picker_html(attrs \\ []) do
    assigns = %{attrs: Map.new(attrs)}

    rendered_to_string(~H"""
    <.date_picker id="due" name="due" {@attrs} />
    """)
  end

  describe "markup" do
    test "the trigger has the caller's id; the other ids derive from it" do
      html = picker_html()

      assert attr_of(html, "button#due", "type") == "button"
      assert attr_of(html, "[data-moja-root]", "id") =~ ~r/^due-[0-9a-z]+$/
      assert attr_of(html, "[data-moja-root]", "data-moja-id") == "due"
      assert attr_of(html, "[data-moja-root]", "phx-update") == "ignore"
      assert attr_of(html, "[data-moja-root]", "data-moja-date-picker") == ""
      assert attr_of(html, "ui-popover", "id") == "due-popover"
      assert attr_of(html, "ui-popover-trigger", "id") == "due-trigger"
      assert attr_of(html, "ui-popover-content", "id") == "due-content"
      assert attr_of(html, "ui-calendar", "id") == "due-calendar"
      assert attr_of(html, "ui-calendar", "data-moja-el") == ""
      assert attr_of(html, "#due-input", "name") == "due"
    end

    test "the value rides a hidden input, form-associated, and data-moja-value" do
      html = picker_html(value: ~D[2026-10-16], required: true)
      assert attr_of(html, "#due-input", "type") == "text"
      assert attr_of(html, "#due-input", "hidden") == ""
      assert attr_of(html, "#due-input", "value") == "2026-10-16"
      assert attr_of(html, "#due-input", "required") == ""
      assert attr_of(html, "[data-moja-root]", "data-moja-value") == "2026-10-16"
      assert attr_of(html, "ui-calendar", "default-value") == "2026-10-16"
    end

    test "the popup opens below, start-aligned, 4 px away, focusing the day with the tab stop" do
      html = picker_html()
      assert attr_of(html, "ui-popover-content", "side") == "bottom"
      assert attr_of(html, "ui-popover-content", "align") == "start"
      assert attr_of(html, "ui-popover-content", "side-offset") == "4"

      assert attr_of(html, "ui-popover-content", "initial-focus") ==
               "ui-calendar-day[tabindex='0']"

      assert attr_of(html, "ui-popover-content", "hidden") == ""
    end

    test "presets: a Today button and one per slot, with ISO dates" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.date_picker id="due" name="due" show_today>
          <:preset value={~D[2026-10-23]}>In a week</:preset>
          <:preset value="2026-10-17">Tomorrow</:preset>
        </.date_picker>
        """)

      assert attr_of(html, "#due-preset-today", "data-moja-preset") == "today"
      assert attr_of(html, "#due-preset-0", "data-moja-preset") == "2026-10-23"
      assert attr_of(html, "#due-preset-1", "data-moja-preset") == "2026-10-17"
      assert "p-2" in classes(html, "ui-popover-content")
      refute "p-2" in classes(picker_html(), "ui-popover-content")
    end

    test "on_change and on_open_change are encoded on the wrapper" do
      html = picker_html(on_change: "picked", on_open_change: "opened", target: "#here")
      assert attr_of(html, "[data-moja-root]", "data-moja-on-change") =~ "picked"
      assert attr_of(html, "[data-moja-root]", "data-moja-on-open-change") =~ "opened"
    end
  end

  test "a form value that is not a date is empty and does not raise" do
    for {sent, shown} <- [
          {"abc", nil},
          {"2026-02-31", nil},
          {"", nil},
          {"2026-10-16", "2026-10-16"}
        ] do
      assigns = %{form: Phoenix.Component.to_form(%{"due" => sent}, as: :task)}
      html = rendered_to_string(~H|<.date_picker field={@form[:due]} id="due" />|)
      assert attr_of(html, "#due-input", "value") == shown
    end
  end

  describe "classes (shadcn new-york v4)" do
    test "the trigger is the box of an input: h-9 rounded-md border-input px-3 shadow-xs" do
      cls = classes(picker_html(), "button#due")

      for c <-
            ~w(h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-xs dark:bg-input/30 data-placeholder:text-muted-foreground) do
        assert c in cls, c
      end

      assert "h-8" in classes(picker_html(size: "sm"), "button#due")
      refute Enum.any?(cls, &String.contains?(&1, "ring-ring/50"))
    end

    test "the trigger draws Lucide calendar, muted" do
      html = picker_html()
      assert html =~ ~r{<button[^>]*id="due".*?<svg[^>]*text-muted-foreground[^>]*>.*?<rect}s
    end

    test "the popup: w-auto p-0 rounded-md border bg-popover shadow-md" do
      cls = classes(picker_html(content_class: "z-60"), "ui-popover-content")

      for c <-
            ~w(w-auto p-0 rounded-md border bg-popover text-popover-foreground shadow-md m-0 z-60) do
        assert c in cls, c
      end
    end
  end

  describe "with a form field" do
    defp field_html(params, errors, used?) do
      params = if used?, do: params, else: Map.put(params, "_unused_birthday", "")
      form = to_form(params, as: :person, errors: errors)
      assigns = %{form: form}

      rendered_to_string(~H"""
      <.date_picker id="birthday" field={@form[:birthday]} />
      """)
    end

    test "name and value come from the field" do
      html = field_html(%{"birthday" => "2000-02-29"}, [], true)
      assert attr_of(html, "#birthday-input", "name") == "person[birthday]"
      assert attr_of(html, "#birthday-input", "value") == "2000-02-29"
      assert html =~ "February 29, 2000"
    end

    test "aria-invalid on the trigger when the field is used and has an error" do
      errors = [birthday: {"can't be blank", []}]

      assert attr_of(
               field_html(%{"birthday" => ""}, errors, true),
               "button#birthday",
               "aria-invalid"
             ) == "true"

      assert attr_of(
               field_html(%{"birthday" => ""}, errors, false),
               "button#birthday",
               "aria-invalid"
             ) == nil
    end

    test "field's yield spreads onto the picker: aria-describedby and aria-invalid on the trigger" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.date_picker id="b" name="b" aria-describedby="b-description b-error" aria-invalid="true" />
        """)

      assert attr_of(html, "button#b", "aria-describedby") == "b-description b-error"
      assert attr_of(html, "button#b", "aria-invalid") == "true"
      assert attr_of(html, "[data-moja-root]", "aria-describedby") == nil
    end
  end

  describe "text" do
    test "English: the placeholder, the date and Today" do
      with_locale("en", fn ->
        assert picker_html() =~ "Pick a date"
        assert picker_html(value: "2026-10-16") =~ "October 16, 2026"

        assert picker_html(show_today: true) =~
                 ~r{id="due-preset-today"[^>]*>\s*Today\s*</button>}

        assert attr_of(picker_html(), "[data-moja-root]", "data-moja-format") ==
                 "{month} {day}, {year}"
      end)
    end

    test "Kiswahili: the placeholder, the date and Today" do
      with_locale("sw", fn ->
        assert picker_html() =~ "Chagua tarehe"
        assert picker_html(value: "2026-10-16") =~ "16 Oktoba 2026"
        assert picker_html(show_today: true) =~ ~r{id="due-preset-today"[^>]*>\s*Leo\s*</button>}

        assert attr_of(picker_html(), "[data-moja-root]", "data-moja-placeholder") ==
                 "Chagua tarehe"

        assert attr_of(picker_html(), "ui-calendar", "week-starts-on") == "1"
      end)
    end

    test "the caller's placeholder wins" do
      with_locale("sw", fn ->
        assert picker_html(placeholder: "Siku") =~ "Siku"
        refute picker_html(placeholder: "Siku") =~ "Chagua tarehe"
      end)
    end
  end

  describe "the examples" do
    import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

    @endpoint MojaUIDocsWeb.Endpoint

    test "every date picker example renders in both languages" do
      conn = build_conn()

      for example <- ~w(basic form presets server_value) do
        {:ok, _view, html} = live(conn, "/examples/date_picker/#{example}?locale=en")
        assert html =~ "<ui-calendar", example

        {:ok, _view, sw} = live(conn, "/examples/date_picker/#{example}?locale=sw")
        assert sw =~ "Chagua tarehe", example
      end

      {:ok, _view, sw} = live(conn, "/examples/date_picker/presets?locale=sw")
      assert sw =~ "Kesho"
      refute sw =~ "Tomorrow"
    end

    test "the form example: form/3 sets the hidden field; errors show once it is used" do
      {:ok, view, html} = live(build_conn(), "/examples/date_picker/form")
      refute html =~ "can&#39;t be blank"

      html =
        view
        |> form("#birthday-form", person: %{name: "Amina", birthday: "1990-06-15"})
        |> render_change()

      assert html =~ ~r{<span id="birthday-chosen"[^>]*>\s*1990-06-15\s*</span>}
      assert attr_of(html, "[data-moja-id=person_birthday]", "data-moja-value") == "1990-06-15"

      html =
        view
        |> form("#birthday-form", person: %{name: "Amina", birthday: ""})
        |> render_submit()

      assert html =~ "can&#39;t be blank"
      assert attr_of(html, "button#person_birthday", "aria-invalid") == "true"

      assert attr_of(html, "button#person_birthday", "aria-describedby") =~
               "person_birthday-error"
    end
  end
end
