defmodule MojaUIDocs.Components.ButtonTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Button

  @variants ~w(default destructive outline secondary ghost link)

  # The class that tells each variant apart, from the shadcn/ui new-york v4 item.
  @variant_class %{
    "default" => "bg-primary",
    "destructive" => "bg-destructive",
    "outline" => "bg-background",
    "secondary" => "bg-secondary",
    "ghost" => "hover:bg-accent",
    "link" => "underline-offset-4"
  }

  @size_class %{
    "default" => "h-9",
    "xs" => "h-6",
    "sm" => "h-8",
    "lg" => "h-10",
    "icon" => "size-9",
    "icon-xs" => "size-6",
    "icon-sm" => "size-8",
    "icon-lg" => "size-10"
  }

  test "the default button has the shadcn shape classes and a button type" do
    assigns = %{}
    html = rendered_to_string(~H"<Button.button>Save</Button.button>")

    assert attr_of(html, "button", "type") == "button"
    assert attr_of(html, "button", "data-slot") == "button"
    assert attr_of(html, "button", "data-variant") == "default"
    assert attr_of(html, "button", "data-size") == "default"

    classes = classes(html, "button")
    assert "h-9" in classes
    assert "rounded-md" in classes
    assert "bg-primary" in classes
    assert "text-primary-foreground" in classes
    assert "text-sm" in classes
    assert "has-[>svg]:px-3" in classes
    refute attr_of(html, "button", "disabled")
    refute attr_of(html, "button", "aria-busy")
  end

  test "size sm is h-8" do
    assigns = %{}
    html = rendered_to_string(~H|<Button.button size="sm">Save</Button.button>|)
    assert "h-8" in classes(html, "button")
    refute "h-9" in classes(html, "button")
  end

  test "every variant renders its own class" do
    for variant <- @variants do
      assigns = %{variant: variant}
      html = rendered_to_string(~H|<Button.button variant={@variant}>x</Button.button>|)

      assert @variant_class[variant] in classes(html, "button"),
             "#{variant} lacks #{@variant_class[variant]}"

      assert attr_of(html, "button", "data-variant") == variant
    end
  end

  test "every size renders its own class" do
    for size <- Map.keys(@size_class) do
      assigns = %{size: size}

      html =
        rendered_to_string(~H|<Button.button size={@size} label="Name">x</Button.button>|)

      assert @size_class[size] in classes(html, "button"), "#{size} lacks #{@size_class[size]}"
    end
  end

  test "an unknown variant or size raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"loud".*variant/s, fn ->
      rendered_to_string(~H|<Button.button variant="loud">x</Button.button>|)
    end

    assert_raise ArgumentError, ~r/"huge".*size/s, fn ->
      rendered_to_string(~H|<Button.button size="huge">x</Button.button>|)
    end
  end

  test "the caller's class wins over the base classes" do
    assigns = %{}
    html = rendered_to_string(~H|<Button.button class="h-12 mt-2">x</Button.button>|)
    classes = classes(html, "button")

    assert "h-12" in classes
    assert "mt-2" in classes
    refute "h-9" in classes
  end

  test "type, form, name, value and phx-click go to the button" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Button.button type="submit" form="f1" name="intent" value="save" phx-click="go" id="b1">
        Save
      </Button.button>
      """)

    assert attr_of(html, "#b1", "type") == "submit"
    assert attr_of(html, "#b1", "form") == "f1"
    assert attr_of(html, "#b1", "name") == "intent"
    assert attr_of(html, "#b1", "value") == "save"
    assert attr_of(html, "#b1", "phx-click") == "go"
  end

  test "disabled sets the disabled attribute" do
    assigns = %{}
    html = rendered_to_string(~H|<Button.button disabled>x</Button.button>|)
    assert attr_of(html, "button", "disabled") == ""
  end

  test "navigate renders a live link with the same classes" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<Button.button navigate="/payments" variant="outline">x</Button.button>|
      )

    assert attr_of(html, "a", "data-phx-link") == "redirect"
    assert attr_of(html, "a", "href") == "/payments"
    assert attr_of(html, "a", "data-slot") == "button"
    assert "rounded-md" in classes(html, "a")
    assert "bg-background" in classes(html, "a")
    refute html =~ "<button"
  end

  test "patch renders a patch link, href renders a plain link" do
    assigns = %{}

    html = rendered_to_string(~H|<Button.button patch="/list?page=2">x</Button.button>|)
    assert attr_of(html, "a", "data-phx-link") == "patch"
    assert attr_of(html, "a", "href") == "/list?page=2"

    html = rendered_to_string(~H|<Button.button href="/docs" target="_blank">x</Button.button>|)
    assert attr_of(html, "a", "href") == "/docs"
    assert attr_of(html, "a", "target") == "_blank"
    refute attr_of(html, "a", "data-phx-link")
  end

  test "a disabled link has aria-disabled and no href" do
    assigns = %{}

    for html <- [
          rendered_to_string(~H|<Button.button href="/docs" disabled>x</Button.button>|),
          rendered_to_string(~H|<Button.button navigate="/docs" disabled>x</Button.button>|),
          rendered_to_string(~H|<Button.button patch="/docs" disabled>x</Button.button>|)
        ] do
      assert attr_of(html, "a", "aria-disabled") == "true"
      assert attr_of(html, "a", "role") == "link"
      refute attr_of(html, "a", "href")
      refute attr_of(html, "a", "data-phx-link")
      assert "aria-disabled:opacity-50" in classes(html, "a")
    end
  end

  test "loading is disabled, busy, and says Loading in English" do
    with_locale("en", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<Button.button loading>Save</Button.button>|)

      assert attr_of(html, "button", "aria-busy") == "true"
      assert attr_of(html, "button", "disabled") == ""
      assert html =~ ~r/<span[^>]*class="sr-only"[^>]*>Loading<\/span>/
      assert html =~ "animate-spin"
      assert html =~ "Save"
      # the spinner comes before the content
      {spin, _} = :binary.match(html, "animate-spin")
      {save, _} = :binary.match(html, "Save")
      assert spin < save
    end)
  end

  test "loading says Inapakia in Kiswahili" do
    with_locale("sw", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<Button.button loading>Save</Button.button>|)

      assert html =~ ~r/<span[^>]*class="sr-only"[^>]*>Inapakia<\/span>/
      refute html =~ "Loading"
    end)
  end

  test "a loading link is a disabled link with a spinner" do
    with_locale("en", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<Button.button href="/docs" loading>x</Button.button>|)

      assert attr_of(html, "a", "aria-disabled") == "true"
      assert attr_of(html, "a", "aria-busy") == "true"
      refute attr_of(html, "a", "href")
      assert html =~ "animate-spin"
    end)
  end

  test "the spinner of an extra small button is smaller" do
    assigns = %{}
    html = rendered_to_string(~H|<Button.button size="xs" loading>x</Button.button>|)
    assert "size-3" in classes(html, "svg")

    html = rendered_to_string(~H|<Button.button loading>x</Button.button>|)
    assert "size-4" in classes(html, "svg")
  end

  test "state shows one label of four, and only loading stops a press" do
    with_locale("en", fn ->
      for {state, text} <- [
            {"idle", "Save"},
            {"loading", "Loading"},
            {"success", "Done"},
            {"error", "Failed"}
          ] do
        assigns = %{state: state}
        html = rendered_to_string(~H|<Button.button state={@state}>Save</Button.button>|)

        shown =
          LazyHTML.query(LazyHTML.from_fragment(html), "[data-slot=button-state][data-shown]")

        assert Enum.count(shown) == 1
        assert shown |> LazyHTML.text() |> String.trim() == text
        assert attr_of(html, "button", "data-state") == state
        assert attr_of(html, "button", "disabled") == if(state == "loading", do: "")
        assert attr_of(html, "button", "aria-busy") == if(state == "loading", do: "true")
      end
    end)
  end

  test "the labels of a state are the caller's, or Kiswahili" do
    with_locale("sw", fn ->
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<Button.button state="idle" loading_label="Saving">x</Button.button>|
        )

      assert html =~ "Saving"
      refute html =~ "Inapakia"
      assert html =~ "Imekamilika"
      assert html =~ "Imeshindwa"
    end)
  end

  test "state raises for an unknown value, a link and an icon size" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"busy"> must be one of idle/, fn ->
      rendered_to_string(~H|<Button.button state="busy">x</Button.button>|)
    end

    assert_raise ArgumentError, ~r/a link leaves the page/, fn ->
      rendered_to_string(~H|<Button.button state="idle" href="/">x</Button.button>|)
    end

    assert_raise ArgumentError, ~r/cannot have an icon size/, fn ->
      rendered_to_string(~H|<Button.button state="idle" size="icon" label="n">x</Button.button>|)
    end
  end

  test "label becomes the aria-label" do
    assigns = %{}
    html = rendered_to_string(~H|<Button.button label="Close">x</Button.button>|)
    assert attr_of(html, "button", "aria-label") == "Close"

    html = rendered_to_string(~H|<Button.button>x</Button.button>|)
    refute attr_of(html, "button", "aria-label")
  end

  test "an icon size without a label raises, naming label and the size" do
    assigns = %{}

    for size <- ~w(icon icon-xs icon-sm icon-lg) do
      assigns = %{size: size}

      error =
        assert_raise ArgumentError, fn ->
          rendered_to_string(~H|<Button.button size={@size}>x</Button.button>|)
        end

      assert error.message =~ "label"
      assert error.message =~ ~s("#{size}")
    end

    # an empty label does not count
    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<Button.button size="icon" label="">x</Button.button>|)
    end

    # a text size needs none, and an icon size with a label renders
    html = rendered_to_string(~H|<Button.button size="sm">x</Button.button>|)
    assert html =~ "<button"
    html = rendered_to_string(~H|<Button.button size="icon" label="Close">x</Button.button>|)
    assert attr_of(html, "button", "aria-label") == "Close"
  end

  test "button_variants/1 returns the classes of the component" do
    assert Button.button_variants() =~ "bg-primary"
    assert Button.button_variants() =~ "h-9"
    assert Button.button_variants(variant: "outline", size: "sm") =~ "bg-background"
    assert Button.button_variants(%{size: "sm"}) =~ "h-8"

    assert_raise ArgumentError, ~r/variant/, fn -> Button.button_variants(variant: "loud") end
  end

  test "no class uses the half-opacity ring, the old focus classes or a physical direction" do
    for variant <- @variants, size <- Map.keys(@size_class) do
      assigns = %{variant: variant, size: size}

      html =
        rendered_to_string(
          ~H|<Button.button variant={@variant} size={@size} label="n">x</Button.button>|
        )

      class = attr_of(html, "button", "class")
      refute class =~ "ring-ring/50"
      refute class =~ "outline-none"
      refute class =~ "focus-visible:ring"
      refute class =~ "focus-visible:border-ring"
      refute class =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
      refute class =~ ~r/rounded(?![-\w])/
    end
  end

  test "the Kiswahili body file lists the attributes of the component" do
    sw = MojaUIDocs.SwDoc.load("button")
    assert sw

    for attr <- ~w(type variant size navigate patch href loading state loading_label success_label
                  error_label disabled label class rest) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :button, attr), "button.sw.md lacks #{attr}"
    end
  end
end
