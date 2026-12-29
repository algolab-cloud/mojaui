defmodule MojaUIDocs.Components.SpinnerTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Spinner

  @size_class %{"sm" => "size-3", "default" => "size-4", "lg" => "size-6", "xl" => "size-8"}

  test "the spinner is the Lucide loader-circle, spinning, and a status in English" do
    with_locale("en", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<Spinner.spinner id="p1" />|)
      classes = classes(html, "#p1")

      assert html =~ "<svg"
      assert attr_of(html, "#p1", "role") == "status"
      assert attr_of(html, "#p1", "aria-label") == "Loading"
      # it is a status with a name, so it must not be hidden from assistive tech
      refute attr_of(html, "#p1", "aria-hidden")
      assert attr_of(html, "#p1", "data-slot") == "spinner"
      assert "animate-spin" in classes
      assert "motion-reduce:animate-none" in classes
      assert "size-4" in classes
      # the loader-circle path of Lucide
      assert html =~ "M21 12a9 9 0 1 1-6.219-8.56"
    end)
  end

  test "the label is Inapakia in Kiswahili" do
    with_locale("sw", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<Spinner.spinner id="p1" />|)

      assert attr_of(html, "#p1", "aria-label") == "Inapakia"
      refute html =~ "Loading"
    end)
  end

  test "a label of the caller's own replaces the built-in word" do
    with_locale("en", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<Spinner.spinner id="p1" label="Saving" />|)
      assert attr_of(html, "#p1", "aria-label") == "Saving"
      refute html =~ "Loading"
    end)
  end

  test "every size renders its own class and replaces the default one" do
    for {size, class} <- @size_class do
      assigns = %{size: size}
      html = rendered_to_string(~H|<Spinner.spinner id="p1" size={@size} />|)
      classes = classes(html, "#p1")

      assert class in classes, "#{size} lacks #{class}"

      for {other, other_class} <- @size_class, other != size do
        refute other_class in classes, "#{size} still has #{other_class}"
      end
    end
  end

  test "an unknown size raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"huge".*size/s, fn ->
      rendered_to_string(~H|<Spinner.spinner size="huge" />|)
    end
  end

  test "the caller's class is merged and the rest is spread" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Spinner.spinner id="p1" class="text-muted-foreground" data-x="y" />|)

    assert "text-muted-foreground" in classes(html, "#p1")
    assert "animate-spin" in classes(html, "#p1")
    assert attr_of(html, "#p1", "data-x") == "y"
  end

  test "the Kiswahili body file lists the attributes of the component" do
    sw = MojaUIDocs.SwDoc.load("spinner")
    assert sw

    for attr <- ~w(size label class rest) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :spinner, attr), "spinner.sw.md lacks #{attr}"
    end
  end

  test "the other signs are one named status, whose parts take turns and can stand still" do
    for {variant, parts} <- [{"dots", 3}, {"bars", 3}, {"grid", 9}] do
      with_locale("sw", fn ->
        assigns = %{variant: variant}
        html = rendered_to_string(~H|<Spinner.spinner id="p1" size="lg" variant={@variant} />|)

        assert attr_of(html, "#p1", "role") == "status"
        assert attr_of(html, "#p1", "aria-label") == "Inapakia"
        assert "size-6" in classes(html, "#p1")
        refute "animate-spin" in classes(html, "#p1")

        drawn = html |> LazyHTML.from_fragment() |> LazyHTML.query("#p1 rect")
        assert Enum.count(drawn) == parts

        delays =
          for class <- LazyHTML.attribute(drawn, "class") do
            assert class =~ "motion-reduce:animate-none"
            Regex.run(~r/animation-delay:([^\]]+)/, class) |> List.last()
          end

        assert length(Enum.uniq(delays)) >= 3
      end)
    end
  end

  test "an unknown variant raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"wheel".*variant/s, fn ->
      rendered_to_string(~H|<Spinner.spinner variant="wheel" />|)
    end
  end
end
