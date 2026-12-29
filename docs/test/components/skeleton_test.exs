defmodule MojaUIDocs.Components.SkeletonTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Skeleton

  test "the skeleton is a pulsing accent block, still under reduced motion" do
    assigns = %{}
    html = rendered_to_string(~H|<Skeleton.skeleton id="k1" />|)
    classes = classes(html, "#k1")

    assert attr_of(html, "#k1", "data-slot") == "skeleton"
    assert "bg-accent" in classes
    assert "animate-pulse" in classes
    assert "rounded-md" in classes
    assert "motion-reduce:animate-none" in classes
  end

  test "the caller's class sizes it and wins over the radius" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<Skeleton.skeleton id="k1" class="size-12 rounded-full" data-x="y" />|
      )

    classes = classes(html, "#k1")
    assert "size-12" in classes
    assert "rounded-full" in classes
    refute "rounded-md" in classes
    assert attr_of(html, "#k1", "data-x") == "y"
  end

  test "it has no content and no text of its own, in English or in Kiswahili" do
    for locale <- ~w(en sw) do
      with_locale(locale, fn ->
        assigns = %{}
        html = rendered_to_string(~H|<Skeleton.skeleton id="k1" class="h-4 w-48" />|)
        assert html =~ ~r/<div[^>]*><\/div>/
        refute html =~ "sr-only"
      end)
    end
  end

  test "the wave crosses the same block, and none stands still" do
    assigns = %{}
    wave = classes(rendered_to_string(~H|<Skeleton.skeleton id="k1" animation="wave" />|), "#k1")
    assert "animate-wave" in wave
    assert "bg-accent" in wave
    assert "motion-reduce:animate-none" in wave
    refute "animate-pulse" in wave

    none = classes(rendered_to_string(~H|<Skeleton.skeleton id="k1" animation="none" />|), "#k1")
    refute Enum.any?(none, &String.starts_with?(&1, "animate-"))
  end

  test "no class uses a palette colour, a hex value or a bare radius" do
    assigns = %{}
    html = rendered_to_string(~H|<Skeleton.skeleton id="k1" />|)
    class = attr_of(html, "#k1", "class")

    refute class =~ ~r/(zinc|slate|gray|neutral|stone)-\d/
    refute class =~ "#"
    refute class =~ ~r/rounded(?![-\w])/
  end

  test "the Kiswahili body file lists the attributes of the component" do
    sw = MojaUIDocs.SwDoc.load("skeleton")
    assert sw

    for attr <- ~w(class rest) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :skeleton, attr), "skeleton.sw.md lacks #{attr}"
    end
  end
end
