defmodule MojaUIDocs.Components.FieldTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest

  alias MojaUI.Components.{Field, Input}

  @endpoint MojaUIDocsWeb.Endpoint

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  # A used field with an error, a used field without, and an unused one.
  defp used_with_error(error \\ {"can't be blank", []}),
    do: user_form(%{"email" => ""}, email: error)

  defp text(html, selector),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> LazyHTML.text()

  defp used_clean, do: user_form(%{"email" => "a@b.co"})
  defp unused, do: user_form(%{"_unused_email" => ""}, email: {"can't be blank", []})

  defp render_field(form, extra \\ []) do
    assigns = %{form: form, extra: extra}

    rendered_to_string(~H"""
    <Field.field :let={c} field={@form[:email]} label="Email" {@extra}>
      <Input.input {c} type="email" />
    </Field.field>
    """)
  end

  describe "the wiring" do
    test "the label is for the input's id, which comes from the form field" do
      html = render_field(used_clean())

      assert attr_of(html, "label", "for") == "user_email"
      assert attr_of(html, "input", "id") == "user_email"
      assert attr_of(html, "input", "name") == "user[email]"
      assert attr_of(html, "input", "value") == "a@b.co"
      assert attr_of(html, "label", "data-slot") == "field-label"
      assert html =~ "Email"
    end

    test "the label has a server-rendered id derived from the control's id" do
      assert attr_of(render_field(used_clean()), "label", "id") == "user_email-label"
      horizontal = render_field(used_clean(), orientation: "horizontal")
      assert attr_of(horizontal, "label", "id") == "user_email-label"
    end

    test "with an id and no form field, the id is shared and part ids derive from it" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <Field.field :let={c} id="city" label="City" description="Where you live.">
          <Input.input {c} />
        </Field.field>
        """)

      assert attr_of(html, "label", "for") == "city"
      assert attr_of(html, "input", "id") == "city"
      assert attr_of(html, "p", "id") == "city-description"
      assert attr_of(html, "input", "aria-describedby") == "city-description"
    end

    test "name and value are handed to the control when there is no form field" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <Field.field :let={c} id="city" name="addr[city]" value="Dodoma" label="City">
          <Input.input {c} />
        </Field.field>
        """)

      assert attr_of(html, "input", "name") == "addr[city]"
      assert attr_of(html, "input", "value") == "Dodoma"
    end

    test "the yielded map names exactly the five keys the card promises" do
      form = used_with_error()
      assigns = %{form: form}

      html =
        rendered_to_string(~H"""
        <Field.field :let={c} field={@form[:email]} label="Email" description="Help">
          <pre id="keys">{c |> Map.keys() |> Enum.sort() |> inspect()}</pre>
        </Field.field>
        """)

      assert text(html, "#keys") ==
               ~s([:"aria-describedby", :"aria-invalid", :id, :name, :value])
    end

    test "a field with neither field nor id raises, naming both" do
      assigns = %{}

      assert_raise ArgumentError, ~r/`field` or `id`/, fn ->
        rendered_to_string(~H"""
        <Field.field :let={c} label="City">
          <Input.input {c} />
        </Field.field>
        """)
      end
    end
  end

  describe "aria-describedby lists only the ids that are rendered" do
    test "nothing rendered, nothing listed" do
      html = render_field(used_clean())

      assert attr_of(html, "input", "aria-describedby") == nil
      assert attr_of(html, "[data-slot=field-description]", "id") == nil
      assert attr_of(html, "[data-slot=field-error]", "id") == nil
    end

    test "the description alone" do
      html = render_field(used_clean(), description: "We never share it.")

      assert attr_of(html, "input", "aria-describedby") == "user_email-description"
      assert attr_of(html, "p", "id") == "user_email-description"
      assert html =~ "We never share it."
    end

    test "after a used input with an error: the description and the error" do
      html = render_field(used_with_error(), description: "We never share it.")

      assert attr_of(html, "input", "aria-describedby") ==
               "user_email-description user_email-error"

      assert attr_of(html, "[data-slot=field-error]", "id") == "user_email-error"
      assert attr_of(html, "input", "aria-invalid") == "true"
    end

    test "the error alone" do
      html = render_field(used_with_error())

      assert attr_of(html, "input", "aria-describedby") == "user_email-error"
    end
  end

  describe "errors" do
    test "show only after the input has been used" do
      for {name, form} <- [
            unused: unused(),
            no_params: user_form(%{}, email: {"can't be blank", []})
          ] do
        html = render_field(form)

        assert attr_of(html, "[data-slot=field-error]", "id") == nil, "#{name} showed an error"
        assert attr_of(html, "input", "aria-invalid") == nil
        assert attr_of(html, "input", "aria-describedby") == nil
        assert attr_of(html, "[data-slot=field]", "data-invalid") == nil
      end
    end

    test "show once used, as a role=alert block in the destructive colour" do
      html = render_field(used_with_error())

      assert attr_of(html, "[data-slot=field-error]", "role") == "alert"
      assert "text-destructive" in classes(html, "[data-slot=field-error]")
      assert "text-sm" in classes(html, "[data-slot=field-error]")
      assert attr_of(html, "[data-slot=field]", "data-invalid") == "true"
      assert text(html, "[data-slot=field-error]") =~ "can't be blank"
    end

    test "a used field with no errors shows none" do
      html = render_field(used_clean())

      assert attr_of(html, "[data-slot=field-error]", "id") == nil
      assert attr_of(html, "input", "aria-invalid") == nil
    end

    test "the errors attribute replaces the field's, and is shown even when unused" do
      html = render_field(unused(), errors: [{"has invalid format", []}])

      assert attr_of(html, "[data-slot=field-error]", "id") == "user_email-error"
      assert html =~ "has invalid format"
      refute html =~ "blank"
      assert attr_of(html, "input", "aria-invalid") == "true"
    end

    test "an empty errors list hides the field's own" do
      html = render_field(used_with_error(), errors: [])

      assert attr_of(html, "[data-slot=field-error]", "id") == nil
    end

    test "a plain string is shown as given, without a trip through Gettext" do
      html = with_locale("sw", fn -> render_field(unused(), errors: ["can't be blank"]) end)

      assert text(html, "[data-slot=field-error]") =~ "can't be blank"
    end

    test "several errors are a list, each message once" do
      errors = [{"has invalid format", []}, {"can't be blank", []}, {"has invalid format", []}]
      html = render_field(unused(), errors: errors)

      assert length(Regex.scan(~r/<li>/, html)) == 2
      assert html =~ "has invalid format"
      assert "ms-4" in classes(html, "[data-slot=field-error] ul")
      assert "list-disc" in classes(html, "[data-slot=field-error] ul")
    end

    test "one error is plain text, not a list" do
      refute render_field(used_with_error()) =~ "<ul"
    end
  end

  describe "errors come from the host's errors domain, in the page's language" do
    test "a message, in English and in Kiswahili" do
      en = with_locale("en", fn -> render_field(used_with_error()) end)
      sw = with_locale("sw", fn -> render_field(used_with_error()) end)

      assert en =~ "blank"
      refute en =~ "tupu"
      assert sw =~ "haiwezi kuwa tupu"
      refute sw =~ "blank"
    end

    test "a message with a count uses the plural and fills in the number" do
      error = {"should be at least %{count} character(s)", [count: 8, validation: :length]}

      en = with_locale("en", fn -> render_field(used_with_error(error)) end)
      sw = with_locale("sw", fn -> render_field(used_with_error(error)) end)

      assert en =~ "should be at least 8 characters"
      assert sw =~ "inapaswa kuwa na angalau herufi 8"
      refute sw =~ "%{count}"

      one = {"should be at least %{count} character(s)", [count: 1, validation: :length]}
      en = with_locale("en", fn -> render_field(used_with_error(one)) end)
      assert en =~ ~r/should be at least 1 character(?!s|\()/
    end

    test "a message the host has no translation for shows in English" do
      html = with_locale("sw", fn -> render_field(used_with_error({"is not a prime", []})) end)

      assert html =~ "is not a prime"
    end
  end

  describe "orientation and state" do
    test "vertical is the default: a column, label then control then text" do
      html = render_field(used_clean(), description: "Help")

      assert attr_of(html, "[data-slot=field]", "role") == "group"
      assert attr_of(html, "[data-slot=field]", "data-orientation") == "vertical"
      classes = classes(html, "[data-slot=field]")
      assert "flex-col" in classes
      assert "flex" in classes
      assert "w-full" in classes
      # shadcn form spacing: label, control, description and error 8px apart
      assert "gap-2" in classes
      assert "data-[invalid=true]:text-destructive" in classes

      assert Regex.scan(~r/<(label|input|p)\b/, html) |> Enum.map(&List.last/1) ==
               ["label", "input", "p"]
    end

    test "horizontal puts the text in a content block beside the control" do
      html = render_field(used_with_error(), orientation: "horizontal", description: "Help")

      assert attr_of(html, "[data-slot=field]", "data-orientation") == "horizontal"
      classes = classes(html, "[data-slot=field]")
      assert "flex-row" in classes
      refute "flex-col" in classes

      content = html |> LazyHTML.from_fragment() |> LazyHTML.query("[data-slot=field-content]")
      assert Enum.count(content) == 1
      assert "flex-col" in classes(html, "[data-slot=field-content]")
      assert attr_of(html, "[data-slot=field-content] label", "for") == "user_email"
      assert attr_of(html, "[data-slot=field-content] p", "id") == "user_email-description"
      assert attr_of(html, "[data-slot=field-content] [role=alert]", "id") == "user_email-error"
      assert attr_of(html, "[data-slot=field] > input", "id") == "user_email"
    end

    test "disabled dims the label group and hands disabled to the control" do
      html = render_field(used_clean(), disabled: true)

      assert attr_of(html, "[data-slot=field]", "data-disabled") == "true"
      assert attr_of(html, "input", "disabled") == ""
      assert "group-data-[disabled=true]/field:opacity-50" in classes(html, "label")
    end

    test "not disabled: no data-disabled and no disabled control" do
      html = render_field(used_clean())

      assert attr_of(html, "[data-slot=field]", "data-disabled") == nil
      assert attr_of(html, "input", "disabled") == nil
    end

    test "the caller's class wins and rest attributes are spread" do
      html = render_field(used_clean(), class: "gap-6 max-w-sm", "data-role": "probe")

      classes = classes(html, "[data-slot=field]")
      assert "gap-6" in classes
      refute "gap-2" in classes
      assert "max-w-sm" in classes
      assert attr_of(html, "[data-slot=field]", "data-role") == "probe"
    end

    test "the label and the description carry shadcn's classes" do
      html = render_field(used_clean(), description: "Help")

      label = classes(html, "label")
      assert "peer/field-label" in label
      assert "w-fit" in label
      assert "leading-none" in label
      assert "text-sm" in label
      assert "font-medium" in label

      description = classes(html, "p")
      assert "text-sm" in description
      assert "text-muted-foreground" in description
      assert "leading-normal" in description
    end

    test "uses no physical direction utility and no bare radius" do
      html = render_field(used_with_error(), description: "Help")

      all = html |> String.split(~r/[\s"]+/) |> Enum.reject(&(&1 == ""))
      refute Enum.any?(all, &String.match?(&1, ~r/^(ml|mr|pl|pr)-\d/))
      refute "rounded" in all
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.Field.{Description, Errors}

    test "description is English by default and Kiswahili on request" do
      with_locale("en", fn ->
        assert Description.title() == "Description and orientation"
        html = render_component(Description, id: "example")
        assert html =~ "This is your public name."

        assert attr_of(html, "#example-username", "aria-describedby") ==
                 "example-username-description"
      end)

      with_locale("sw", fn ->
        assert Description.title() == "Maelezo na mwelekeo"
        html = render_component(Description, id: "example")
        assert html =~ "Hili ni jina lako la umma."
        refute html =~ "This is your public name."
      end)
    end

    test "description includes a horizontal field and a disabled one" do
      html = with_locale("en", fn -> render_component(Description, id: "example") end)

      assert attr_of(html, "#example-city", "id") == "example-city"
      assert html =~ ~s(data-orientation="horizontal")
      assert attr_of(html, "#example-locked", "disabled") == ""
    end

    test "errors shows translated, announced messages in both languages" do
      en = with_locale("en", fn -> render_component(Errors, id: "example") end)
      sw = with_locale("sw", fn -> render_component(Errors, id: "example") end)

      assert text(en, "[data-slot=field-error]") =~ "can't be blank"
      assert en =~ "should be at least 8 characters"
      assert sw =~ "haiwezi kuwa tupu"
      assert sw =~ "inapaswa kuwa na angalau herufi 8"
      assert sw =~ "muundo si sahihi"

      assert attr_of(sw, "#example-name", "aria-invalid") == "true"

      assert attr_of(sw, "#example-email", "aria-describedby") ==
               "example-email-description example-email-error"
    end
  end

  describe "the form example" do
    defp open(locale), do: live(build_conn(), "/examples/field/form?locale=#{locale}")

    defp change(view, account) do
      view |> form("#example-form") |> render_change(%{"account" => account})
    end

    test "starts clean: no error, no alert, a label for every input" do
      {:ok, view, html} = open("en")

      refute has_element?(view, "[role=alert]")
      refute has_element?(view, "[aria-invalid=true]")

      for field <- ~w(name email password) do
        assert attr_of(html, ~s(label[for="account_#{field}"]), "for") == "account_#{field}"
        assert attr_of(html, "#account_#{field}", "name") == "account[#{field}]"
      end
    end

    test "typing keeps its value, and an error shows only for an input that was used" do
      {:ok, view, _html} = open("en")

      html =
        change(view, %{
          "name" => "",
          "email" => "x",
          "password" => "",
          "_unused_email" => "",
          "_unused_password" => ""
        })

      # `name` is used and blank; email and password still carry `_unused_`.
      assert attr_of(html, "#account_name", "aria-invalid") == "true"
      assert attr_of(html, "#account_name", "aria-describedby") == "account_name-error"
      assert attr_of(html, "#account_email", "aria-invalid") == nil
      assert attr_of(html, "#account_password", "aria-invalid") == nil
      assert has_element?(view, "#account_name-error[role=alert]", "can't be blank")

      html =
        change(view, %{
          "name" => "Amina",
          "email" => "x",
          "password" => "",
          "_unused_password" => ""
        })

      assert attr_of(html, "#account_name", "value") == "Amina"
      assert attr_of(html, "#account_name", "aria-invalid") == nil
      assert attr_of(html, "#account_email", "aria-invalid") == "true"
      assert has_element?(view, "#account_email-error", "has invalid format")
    end

    test "the error text follows the page's language" do
      {:ok, view, _html} = open("sw")

      change(view, %{
        "name" => "",
        "email" => "a@b.co",
        "password" => "abc",
        "_unused_email" => ""
      })

      assert has_element?(view, "#account_name-error", "haiwezi kuwa tupu")
      assert has_element?(view, "#account_password-error", "inapaswa kuwa na angalau herufi 8")
    end

    test "submitting an invalid form shows every error at once" do
      {:ok, view, _html} = open("en")

      html =
        view
        |> form("#example-form", account: %{"name" => "", "email" => "", "password" => ""})
        |> render_submit()

      for field <- ~w(name email password) do
        assert attr_of(html, "#account_#{field}", "aria-invalid") == "true"
        assert has_element?(view, "#account_#{field}-error[role=alert]")
      end

      refute has_element?(view, "#example-saved")
    end

    test "submitting a valid form says so, in the page's language" do
      {:ok, view, _html} = open("sw")

      view
      |> form("#example-form",
        account: %{"name" => "Amina", "email" => "amina@example.com", "password" => "longenough"}
      )
      |> render_submit()

      assert has_element?(view, "#example-saved[role=status]", "Akaunti imefunguliwa kwa Amina.")
      refute has_element?(view, "[role=alert]")
    end
  end

  describe "mark, description above and movement" do
    defp render_marked(extra) do
      assigns = %{extra: Map.new(extra)}

      rendered_to_string(~H"""
      <Field.field :let={c} id="who" label="Name" description="Help" {@extra}>
        <input id={c.id} />
      </Field.field>
      """)
    end

    test "required is a star that is read as a word, optional is in words" do
      with_locale("en", fn ->
        html = render_marked(mark: "required")
        assert html =~ ~s(<span aria-hidden="true">*</span>)
        assert html =~ ~s|<span class="sr-only">(required)</span>|
        assert render_marked(mark: "optional") =~ "(optional)"
      end)

      with_locale("sw", fn ->
        assert render_marked(mark: "required") =~ "(inahitajika)"
        assert render_marked(mark: "optional") =~ "(si lazima)"
      end)

      refute render_marked([]) =~ "field-mark"
    end

    test "the description goes before the control, once" do
      assert render_marked([]) =~ ~r/<input.*field-description/s

      above = render_marked(description_position: "above")
      assert above =~ ~r/field-description.*<input/s
      assert length(String.split(above, "who-description")) == 2
    end

    test "an error opens over its height only when asked" do
      refute render_marked(errors: ["Wrong"]) =~ "starting:"

      html = render_marked(errors: ["Wrong"], animate: true)
      error = classes(html, "[data-slot=field-error]")
      assert "starting:grid-rows-[0fr]" in error
      assert "duration-(--motion-base)" in error
      assert attr_of(html, "[data-slot=field-error]", "role") == "alert"
      assert html =~ "Wrong"
    end
  end
end
